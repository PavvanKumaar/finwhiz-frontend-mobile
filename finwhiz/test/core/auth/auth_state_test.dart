import 'package:flutter_test/flutter_test.dart';
import 'package:finwhiz/core/auth/auth_state.dart';
import 'package:finwhiz/core/models/app_error.dart';
import 'package:finwhiz/core/models/user_model.dart';
import 'package:finwhiz/features/auth/data/session_api.dart';

void main() {
  group('AuthState Getters Across All 9 States', () {
    final user = UserModel(
      id: 1,
      email: 'test@example.com',
      fullName: 'Test User',
    );
    const session = SessionInfo(device: 'Test Device');

    final states = <AuthState, Map<String, dynamic>>{
      const AuthInitial(): {'isLoading': false, 'isAuthenticated': false, 'user': null},
      const AuthValidating(): {'isLoading': true, 'isAuthenticated': false, 'user': null},
      AuthAuthenticated(user: user, session: session): {'isLoading': false, 'isAuthenticated': true, 'user': user},
      const AuthUnauthenticated(): {'isLoading': false, 'isAuthenticated': false, 'user': null},
      const AuthRefreshing(): {'isLoading': true, 'isAuthenticated': false, 'user': null},
      const AuthLoggingIn(): {'isLoading': true, 'isAuthenticated': false, 'user': null},
      const AuthRequires2FA('t***@example.com'): {'isLoading': false, 'isAuthenticated': false, 'user': null},
      const AuthLoggingOut(): {'isLoading': true, 'isAuthenticated': false, 'user': null},
      const AuthErrorState(AuthError(AuthErrorKind.invalidCredentials)): {'isLoading': false, 'isAuthenticated': false, 'user': null},
    };

    test('verifies exactly 9 states are tested', () {
      expect(states.length, 9);
    });

    states.forEach((state, expected) {
      test('${state.runtimeType} getters check', () {
        expect(state.isLoading, expected['isLoading'], reason: '${state.runtimeType}.isLoading');
        expect(state.isAuthenticated, expected['isAuthenticated'], reason: '${state.runtimeType}.isAuthenticated');
        expect(state.user, expected['user'], reason: '${state.runtimeType}.user');
      });
    });
  });
}
