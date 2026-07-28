import 'dart:async';

import '../../../core/models/app_error.dart';
import '../../../core/models/user_model.dart';
import '../../../core/network/token_storage.dart';
import 'auth_api.dart';
import 'oauth_config.dart';
import 'session_api.dart';
import 'signup_api.dart';

class AuthSessionPair {
  final UserModel user;
  final SessionInfo session;

  const AuthSessionPair({required this.user, required this.session});
}

class AuthLoginResult {
  final bool requiresTwoFactor;
  final AuthSessionPair? pair;
  final AuthTokens? tokens;

  const AuthLoginResult.requires2FA()
      : requiresTwoFactor = true,
        pair = null,
        tokens = null;

  const AuthLoginResult.authenticated({
    required AuthSessionPair this.pair,
    required AuthTokens this.tokens,
  }) : requiresTwoFactor = false;
}

class AuthRepository {
  AuthRepository({
    AuthApi? authApi,
    SessionApiInterface? sessionApi,
    SignupApiInterface? signupApi,
    TokenStorage? tokenStorage,
  })  : _authApi = authApi ?? AuthApi(),
        _sessionApi = sessionApi ?? SessionApiStub(),
        _signupApi = signupApi,
        _tokenStorage = tokenStorage ?? TokenStorage.instance;

  final AuthApi _authApi;
  final SessionApiInterface _sessionApi;
  final SignupApiInterface? _signupApi;
  final TokenStorage _tokenStorage;

  Future<AuthSessionPair> validateSession() async {
    final session = await _sessionApi.getSession();
    final user = await _authApi.me();
    return AuthSessionPair(user: user, session: session);
  }

  Future<AuthLoginResult> login({
    required String email,
    required String password,
  }) async {
    final result = await _authApi.login(email: email, password: password);
    if (result.requiresTwoFactor) {
      return const AuthLoginResult.requires2FA();
    }
    final pair = await validateSession();
    return AuthLoginResult.authenticated(pair: pair, tokens: result.tokens!);
  }

  Future<AuthSessionPair> verifyTwoFactor({
    required String email,
    required String password,
    required String code,
  }) async {
    await _authApi.verifyTwoFactorLogin(
      email: email,
      password: password,
      code: code,
    );
    return validateSession();
  }

  Future<void> logout() async {
    try {
      await _sessionApi.revokeAllSessions();
    } catch (_) {
      // Ignore network errors during logout cleanup
    }
    await _tokenStorage.clear();
  }

  Future<void> logoutAll() async {
    await _sessionApi.revokeAllSessions();
    await _tokenStorage.clear();
  }

  Future<String?> refreshToken() async {
    return _tokenStorage.accessToken;
  }

  Future<void> sendOtp({required String email}) async {
    if (_signupApi == null) {
      throw const ServerError('SignupApi not configured');
    }
    await _signupApi!.sendOtp(OtpRequest(email: email));
  }

  Future<OtpVerifyResponse> verifyOtp({
    required String email,
    required String code,
  }) async {
    if (_signupApi == null) {
      throw const ServerError('SignupApi not configured');
    }
    return _signupApi!.verifyOtp(OtpVerifyRequest(email: email, code: code));
  }

  Future<AuthSessionPair> loginWithOAuth(OAuthProviderConfig config) async {
    if (_signupApi == null) {
      throw const ServerError('SignupApi not configured');
    }
    final user = await _signupApi!.signupWithGoogle();
    final session = await _sessionApi.getSession();
    return AuthSessionPair(user: user, session: session);
  }
}
