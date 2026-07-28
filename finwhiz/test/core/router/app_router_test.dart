import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:finwhiz/core/auth/auth_state.dart';
import 'package:finwhiz/core/auth/user_cache_storage.dart';
import 'package:finwhiz/core/models/app_error.dart';
import 'package:finwhiz/core/models/user_model.dart';
import 'package:finwhiz/core/providers/auth_provider.dart';
import 'package:finwhiz/core/providers/currency_provider.dart';
import 'package:finwhiz/core/providers/finance_provider.dart';
import 'package:finwhiz/core/providers/theme_provider.dart';
import 'package:finwhiz/core/router/app_router.dart';
import 'package:finwhiz/features/auth/data/auth_repository.dart';
import 'package:finwhiz/features/auth/data/session_api.dart';
import 'package:finwhiz/core/providers/tracker_provider.dart';

class FakeUserCacheStorage extends UserCacheStorage {
  UserModel? cached;
  @override
  Future<void> saveUser(UserModel user) async => cached = user;
  @override
  Future<UserModel?> getUser() async => cached;
  @override
  Future<void> clear() async => cached = null;
}

class FakeAuthRepository extends AuthRepository {
  Completer<AuthSessionPair>? delay;
  AuthSessionPair? pair;
  Object? error;

  @override
  Future<AuthSessionPair> validateSession() async {
    if (delay != null) await delay!.future;
    if (error != null) throw error!;
    return pair ?? AuthSessionPair(
      user: UserModel(id: 1, email: 'test@example.com'),
      session: const SessionInfo(device: 'test'),
    );
  }
}

void main() {
  group('AppRouter Route Guarding & Deep Link Tests', () {
    late FakeAuthRepository repository;
    late FakeUserCacheStorage userCache;
    late AuthProvider authProvider;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      repository = FakeAuthRepository();
      userCache = FakeUserCacheStorage();
      authProvider = AuthProvider(
        repository: repository,
        userCacheStorage: userCache,
      );
      AppRouter.intendedLocation = null;
    });

    tearDown(() {
      authProvider.dispose();
    });

    testWidgets('cold-start deep link to /profile redirects to /loading, then to /profile after auth confirms', (tester) async {
      repository.delay = Completer<AuthSessionPair>();
      final router = AppRouter.build(authProvider);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
            ChangeNotifierProvider(create: (_) => CurrencyProvider()),
            ChangeNotifierProvider(create: (_) => ThemeProvider()),
            ChangeNotifierProvider(create: (_) => FinanceProvider()),
            ChangeNotifierProvider(create: (_) => TrackerProvider()),
          ],
          child: MaterialApp.router(
            routerConfig: router,
          ),
        ),
      );

      // Trigger cold start validation while navigating to deep link
      authProvider.validateSession();
      router.go('/profile');
      await tester.pump();

      // Should be redirected to /loading because state is AuthValidating
      expect(router.routerDelegate.currentConfiguration.uri.toString(), '/loading');

      // Now complete the authentication check
      repository.delay!.complete(
        AuthSessionPair(
          user: UserModel(id: 1, email: 'test@example.com'),
          session: const SessionInfo(device: 'test'),
        ),
      );

      await tester.pumpAndSettle();

      // After settling, should be on intended location /profile (or redirected appropriately)
      expect(router.routerDelegate.currentConfiguration.uri.toString(), '/profile');
    });

    testWidgets('unauthenticated deep link redirects to /login with return path preserved', (tester) async {
      repository.error = const AuthError(AuthErrorKind.sessionExpired, 'Expired');
      final router = AppRouter.build(authProvider);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
            ChangeNotifierProvider(create: (_) => CurrencyProvider()),
            ChangeNotifierProvider(create: (_) => ThemeProvider()),
            ChangeNotifierProvider(create: (_) => FinanceProvider()),
            ChangeNotifierProvider(create: (_) => TrackerProvider()),
          ],
          child: MaterialApp.router(
            routerConfig: router,
          ),
        ),
      );

      await authProvider.validateSession();
      await tester.pumpAndSettle();

      router.go('/profile');
      await tester.pumpAndSettle();

      expect(router.routerDelegate.currentConfiguration.uri.path, '/login');
      expect(router.routerDelegate.currentConfiguration.uri.queryParameters['returnTo'], '/profile');
    });
  });
}
