import 'package:flutter/material.dart';

import 'auth_service.dart';
import 'auth_state.dart';
import 'google_sign_in_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final GoogleSignInService _googleSignInService;

  AuthState _state = const AuthInitial();

  AuthState get state => _state;
  AuthService get authService => _authService;

  AuthProvider({
    required AuthService authService,
    GoogleSignInService? googleSignInService,
  })  : _authService = authService,
        _googleSignInService = googleSignInService ??
            GoogleSignInService(authService: authService);

  Future<void> signInWithGoogle() async {
    _state = const AuthAuthenticating();
    notifyListeners();

    try {
      final result = await _googleSignInService.signIn();

      if (result.success) {
        _state = AuthAuthenticated(
          displayName: result.displayName,
          email: result.email,
          photoUrl: result.photoUrl,
        );
      } else {
        _state = AuthError(_mapError(result.error));
      }
    } catch (e) {
      _state = const AuthError('An unexpected error occurred. Please try again.');
    }

    notifyListeners();
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _state = const AuthAuthenticating();
    notifyListeners();

    try {
      final result = await _authService.signInWithEmail(
        email: email,
        password: password,
      );

      if (result.success) {
        _state = AuthAuthenticated(
          displayName: result.displayName,
          email: result.email,
          photoUrl: result.photoUrl,
        );
      } else {
        _state = AuthError(
            result.errorMessage ?? 'Login failed. Please try again.');
      }
    } catch (e) {
      _state = const AuthError('An unexpected error occurred. Please try again.');
    }

    notifyListeners();
  }

  Future<void> signOut() async {
    await _googleSignInService.signOut();
    _state = const AuthInitial();
    notifyListeners();
  }

  String _mapError(GoogleSignInError? error) {
    switch (error) {
      case GoogleSignInError.networkError:
        return 'Network error. Please check your connection.';
      case GoogleSignInError.signInCanceled:
        return 'Sign-in was canceled.';
      case GoogleSignInError.signInFailed:
        return 'Sign-in failed. Please try again.';
      case GoogleSignInError.signInRequired:
        return 'Please sign in to continue.';
      case GoogleSignInError.invalidServerAuthCode:
        return 'Authentication error. Please try again.';
      case GoogleSignInError.unknown:
        return 'An error occurred. Please try again.';
      case null:
        return 'An error occurred. Please try again.';
    }
  }
}
