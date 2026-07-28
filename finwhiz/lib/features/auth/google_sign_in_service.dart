import 'dart:async';

import 'package:google_sign_in/google_sign_in.dart';

import 'auth_service.dart';

enum GoogleSignInError {
  networkError,
  signInCanceled,
  signInFailed,
  signInRequired,
  invalidServerAuthCode,
  unknown,
}

class GoogleSignInResult {
  final bool success;
  final GoogleSignInError? error;
  final String? idToken;
  final String? displayName;
  final String? email;
  final String? photoUrl;

  const GoogleSignInResult({
    required this.success,
    this.error,
    this.idToken,
    this.displayName,
    this.email,
    this.photoUrl,
  });

  factory GoogleSignInResult.success({
    required String idToken,
    String? displayName,
    String? email,
    String? photoUrl,
  }) {
    return GoogleSignInResult(
      success: true,
      idToken: idToken,
      displayName: displayName,
      email: email,
      photoUrl: photoUrl,
    );
  }

  factory GoogleSignInResult.failure(GoogleSignInError error) {
    return GoogleSignInResult(
      success: false,
      error: error,
    );
  }
}

class GoogleSignInService {
  final GoogleSignIn _googleSignIn;
  final AuthService _authService;

  GoogleSignInService({
    GoogleSignIn? googleSignIn,
    required AuthService authService,
  })  : _googleSignIn = googleSignIn ?? GoogleSignIn(),
        _authService = authService;

  Future<GoogleSignInResult> signIn() async {
    try {
      final account = await _googleSignIn.signIn();

      if (account == null) {
        return GoogleSignInResult.failure(GoogleSignInError.signInCanceled);
      }

      final authentication = await account.authentication;
      final idToken = authentication.idToken;

      if (idToken == null) {
        return GoogleSignInResult.failure(
            GoogleSignInError.invalidServerAuthCode);
      }

      await _authService.signInWithGoogle(
        idToken: idToken,
        displayName: account.displayName,
        email: account.email,
        photoUrl: account.photoUrl,
      );

      return GoogleSignInResult.success(
        idToken: idToken,
        displayName: account.displayName,
        email: account.email,
        photoUrl: account.photoUrl,
      );
    } catch (error) {
      final googleSignInError = _mapError(error);
      return GoogleSignInResult.failure(googleSignInError);
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _authService.signOut();
  }

  GoogleSignInError _mapError(dynamic error) {
    final errorString = error.toString().toLowerCase();

    if (errorString.contains('network') ||
        errorString.contains('socket') ||
        errorString.contains('connection')) {
      return GoogleSignInError.networkError;
    }

    if (errorString.contains('canceled') || errorString.contains('cancelled')) {
      return GoogleSignInError.signInCanceled;
    }

    if (errorString.contains('sign_in_required') ||
        errorString.contains('sign in required')) {
      return GoogleSignInError.signInRequired;
    }

    if (errorString.contains('invalid_server_auth_code') ||
        errorString.contains('invalid server auth code')) {
      return GoogleSignInError.invalidServerAuthCode;
    }

    return GoogleSignInError.signInFailed;
  }
}
