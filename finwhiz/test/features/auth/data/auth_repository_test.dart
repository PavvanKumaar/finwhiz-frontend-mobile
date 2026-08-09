

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finwhiz/core/models/app_error.dart';
import 'package:finwhiz/core/models/user_model.dart';
import 'package:finwhiz/features/auth/data/auth_api.dart';
import 'package:finwhiz/features/auth/data/auth_repository.dart';
import 'package:finwhiz/features/auth/data/oauth_config.dart';
import 'package:finwhiz/features/auth/data/session_api.dart';
import 'package:finwhiz/features/auth/data/signup_api.dart';

class FakeAuthApi extends AuthApi {
  Object? errorToThrow;
  LoginResult? loginResult;
  UserModel? userToReturn;

  @override
  Future<UserModel> me() async {
    if (errorToThrow != null) throw errorToThrow!;
    return userToReturn ?? UserModel(id: 1, email: 'test@example.com');
  }

  @override
  Future<LoginResult> login({required String email, required String password}) async {
    if (errorToThrow != null) throw errorToThrow!;
    return loginResult ?? LoginResult.tokens(AuthTokens(accessToken: 'acc', refreshToken: 'ref'));
  }

  @override
  Future<AuthTokens> verifyTwoFactorLogin({
    required String email,
    required String password,
    required String code,
  }) async {
    if (errorToThrow != null) throw errorToThrow!;
    return AuthTokens(accessToken: 'acc-2fa', refreshToken: 'ref-2fa');
  }
}

class FakeSignupApi implements SignupApiInterface {
  Object? errorToThrow;

  @override
  Future<void> sendOtp(OtpRequest request) async {
    if (errorToThrow != null) throw errorToThrow!;
  }

  @override
  Future<void> resendOtp(String email) async {
    if (errorToThrow != null) throw errorToThrow!;
  }

  @override
  Future<OtpVerifyResponse> verifyOtp(OtpVerifyRequest request) async {
    if (errorToThrow != null) throw errorToThrow!;
    return const OtpVerifyResponse(
      verified: true,
      registrationToken: 'otp-registration-token',
    );
  }

  @override
  Future<void> completeRegistration({required String registrationToken, required String password}) async {
    if (errorToThrow != null) throw errorToThrow!;
  }

  @override
  Future<UserModel> signupWithEmail(SignupRequest request) async {
    if (errorToThrow != null) throw errorToThrow!;
    return UserModel(id: 2, email: request.email);
  }

  @override
  Future<GoogleAuthResult> signupWithGoogle() async {
    if (errorToThrow != null) throw errorToThrow!;
    return GoogleAuthResult(user: UserModel(id: 3, email: 'google@example.com'), isNewUser: true);
  }

  @override
  Future<GoogleAuthResult> exchangeGoogleIdToken(String idToken) async {
    if (errorToThrow != null) throw errorToThrow!;
    return GoogleAuthResult(user: UserModel(id: 3, email: 'google@example.com'), isNewUser: true);
  }
}

void main() {
  group('AuthRepository error flow and mapping tests', () {
    late FakeAuthApi authApi;
    late FakeSignupApi signupApi;
    late AuthRepository repo;

    setUp(() {
      authApi = FakeAuthApi();
      signupApi = FakeSignupApi();
      repo = AuthRepository(
        authApi: authApi,
        sessionApi: SessionApiStub(),
        signupApi: signupApi,
      );
    });

    test('validateSession lets typed AppError flow through without re-wrapping', () async {
      authApi.errorToThrow = const AuthError(AuthErrorKind.sessionExpired);
      expect(
        () => repo.validateSession(),
        throwsA(isA<AuthError>().having((e) => e.kind, 'kind', AuthErrorKind.sessionExpired)),
      );
    });

    test('login lets OfflineError flow through on failure', () async {
      authApi.errorToThrow = const OfflineError('No network');
      expect(
        () => repo.login(email: 'test@example.com', password: 'password'),
        throwsA(isA<OfflineError>()),
      );
    });

    test('login returns requires2FA when backend requires 2FA', () async {
      authApi.loginResult = LoginResult.requiresTwoFactor();
      final res = await repo.login(email: 'test@example.com', password: 'password');
      expect(res.requiresTwoFactor, isTrue);
    });

    test('verifyTwoFactor lets ValidationError flow through', () async {
      authApi.errorToThrow = const ValidationError([]);
      expect(
        () => repo.verifyTwoFactor(email: 'test@example.com', password: 'pw', code: '123456'),
        throwsA(isA<ValidationError>()),
      );
    });

    test('sendOtp and verifyOtp flow typed errors through from SignupApi', () async {
      signupApi.errorToThrow = const ServerError('SMS failed');
      expect(
        () => repo.sendOtp(email: 'test@example.com'),
        throwsA(isA<ServerError>()),
      );
    });

    test('loginWithOAuth returns session pair on success', () async {
      const config = OAuthProviderConfig(
        id: 'google',
        displayName: 'Google',
        iconAsset: 'assets/google.png',
        brandColor: Color(0xFF000000),
      );
      final res = await repo.loginWithOAuth(config);
      expect(res.pair.user.email, 'google@example.com');
      expect(res.pair.session.device, isNotEmpty);
    });
  });
}
