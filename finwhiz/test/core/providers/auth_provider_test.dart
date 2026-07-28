import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:finwhiz/core/auth/auth_state.dart';
import 'package:finwhiz/core/auth/loading_key.dart';
import 'package:finwhiz/core/auth/user_cache_storage.dart';
import 'package:finwhiz/core/models/app_error.dart';
import 'package:finwhiz/core/models/user_model.dart';
import 'package:finwhiz/core/providers/auth_provider.dart';
import 'package:finwhiz/features/auth/data/auth_api.dart';
import 'package:finwhiz/features/auth/data/auth_repository.dart';
import 'package:finwhiz/features/auth/data/session_api.dart';

class FakeUserCacheStorage extends UserCacheStorage {
  UserModel? cached;

  @override
  Future<void> saveUser(UserModel user) async {
    cached = user;
  }

  @override
  Future<UserModel?> getUser() async {
    return cached;
  }

  @override
  Future<void> clear() async {
    cached = null;
  }
}

class FakeAuthRepository extends AuthRepository {
  Object? errorToThrow;
  AuthSessionPair? pairToReturn;
  AuthLoginResult? loginResult;
  int loginCallCount = 0;
  int logoutAllCallCount = 0;
  Completer<void>? loginDelay;

  @override
  Future<AuthSessionPair> validateSession() async {
    if (loginDelay != null) {
      await loginDelay!.future;
    }
    if (errorToThrow != null) throw errorToThrow!;
    return pairToReturn ??
        AuthSessionPair(
          user: UserModel(id: 1, email: 'test@example.com'),
          session: const SessionInfo(device: 'test'),
        );
  }

  @override
  Future<AuthLoginResult> login({required String email, required String password}) async {
    loginCallCount++;
    if (loginDelay != null) {
      await loginDelay!.future;
    }
    if (errorToThrow != null) throw errorToThrow!;
    return loginResult ??
        AuthLoginResult.authenticated(
          pair: pairToReturn ??
              AuthSessionPair(
                user: UserModel(id: 1, email: email),
                session: const SessionInfo(device: 'test'),
              ),
          tokens: AuthTokens(accessToken: 'acc', refreshToken: 'ref'),
        );
  }

  @override
  Future<AuthSessionPair> verifyTwoFactor({
    required String email,
    required String password,
    required String code,
  }) async {
    if (errorToThrow != null) throw errorToThrow!;
    return pairToReturn ??
        AuthSessionPair(
          user: UserModel(id: 1, email: email),
          session: const SessionInfo(device: 'test'),
        );
  }

  @override
  Future<void> logout() async {
    if (errorToThrow != null) throw errorToThrow!;
  }

  @override
  Future<void> logoutAll() async {
    logoutAllCallCount++;
    if (errorToThrow != null) throw errorToThrow!;
  }
}

void main() {
  group('AuthProvider Section 7 & 8 Unit Tests', () {
    late FakeAuthRepository repository;
    late FakeUserCacheStorage userCache;
    late StreamController<void> logoutController;
    late AuthProvider authProvider;

    setUp(() {
      repository = FakeAuthRepository();
      userCache = FakeUserCacheStorage();
      logoutController = StreamController<void>.broadcast();
      authProvider = AuthProvider(
        repository: repository,
        logoutStream: logoutController.stream,
        userCacheStorage: userCache,
      );
    });

    tearDown(() {
      authProvider.dispose();
      logoutController.close();
    });

    test('cold start success: validateSession emits AuthValidating then AuthAuthenticated', () async {
      expect(authProvider.state, isA<AuthInitial>());

      final future = authProvider.validateSession();
      expect(authProvider.state, isA<AuthValidating>());

      await future;
      expect(authProvider.state, isA<AuthAuthenticated>());
      expect((authProvider.state as AuthAuthenticated).user.email, 'test@example.com');
      expect(authProvider.currentUser?.email, 'test@example.com');
    });

    test('cold start failure: validateSession failure emits AuthUnauthenticated', () async {
      repository.errorToThrow = const AuthError(AuthErrorKind.sessionExpired, 'No token');

      await authProvider.validateSession();
      expect(authProvider.state, isA<AuthUnauthenticated>());
      expect(authProvider.currentUser, isNull);
    });

    test('401 -> logout event: logoutStream triggers AuthUnauthenticated without network call', () async {
      await authProvider.validateSession();
      expect(authProvider.state, isA<AuthAuthenticated>());

      logoutController.add(null);
      await Future.delayed(Duration.zero);

      expect(authProvider.state, isA<AuthUnauthenticated>());
    });

    test('race condition: two concurrent login calls only call repository once and both return same result', () async {
      repository.loginDelay = Completer<void>();

      final future1 = authProvider.login('user@test.com', 'pass');
      final future2 = authProvider.login('user@test.com', 'pass');

      expect(authProvider.isLoadingFor(LoadingKey.loginButton), isTrue);

      repository.loginDelay!.complete();

      final res1 = await future1;
      final res2 = await future2;

      expect(res1, isTrue);
      expect(res2, isTrue);
      expect(repository.loginCallCount, 1);
      expect(authProvider.state, isA<AuthAuthenticated>());
      expect(authProvider.isLoadingFor(LoadingKey.loginButton), isFalse);
    });

    test('requires2FA flow: login emits AuthRequires2FA with masked email, verifyTwoFactor authenticates', () async {
      repository.loginResult = const AuthLoginResult.requires2FA();

      final loginSuccess = await authProvider.login('john.doe@example.com', 'pass123');
      expect(loginSuccess, isFalse);
      expect(authProvider.state, isA<AuthRequires2FA>());
      expect((authProvider.state as AuthRequires2FA).maskedEmail, 'j***e@example.com');

      final verifySuccess = await authProvider.verifyTwoFactor(
        email: 'john.doe@example.com',
        password: 'pass123',
        code: '123456',
      );
      expect(verifySuccess, isTrue);
      expect(authProvider.state, isA<AuthAuthenticated>());
    });

    test('logoutAll flow: emits AuthLoggingOut then AuthUnauthenticated and calls repository', () async {
      await authProvider.validateSession();
      expect(authProvider.state, isA<AuthAuthenticated>());

      final future = authProvider.logoutAll();
      expect(authProvider.state, isA<AuthLoggingOut>());
      expect(authProvider.isLoadingFor(LoadingKey.logoutButton), isTrue);

      await future;
      expect(authProvider.state, isA<AuthUnauthenticated>());
      expect(authProvider.isLoadingFor(LoadingKey.logoutButton), isFalse);
      expect(repository.logoutAllCallCount, 1);
    });

    test('cold-start cached user display before network response', () async {
      userCache.cached = UserModel(id: 42, email: 'cached@example.com', fullName: 'Cached User');
      repository.loginDelay = Completer<void>();

      final future = authProvider.validateSession();

      // Give microtasks a chance to run so getUser() resolves
      await Future.delayed(Duration.zero);
      expect(authProvider.state, isA<AuthValidating>());
      expect(authProvider.currentUser?.email, 'cached@example.com');
      expect(authProvider.currentUser?.fullName, 'Cached User');

      repository.loginDelay!.complete();
      await future;
      expect(authProvider.state, isA<AuthAuthenticated>());
      expect(authProvider.currentUser?.email, 'test@example.com');
    });
  });
}
