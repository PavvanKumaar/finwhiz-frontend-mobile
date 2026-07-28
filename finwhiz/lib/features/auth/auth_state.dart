import 'package:flutter/foundation.dart';

@immutable
sealed class AuthState {
  const AuthState();
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthAuthenticating extends AuthState {
  const AuthAuthenticating();
}

final class AuthAuthenticated extends AuthState {
  final String? displayName;
  final String? email;
  final String? photoUrl;

  const AuthAuthenticated({
    this.displayName,
    this.email,
    this.photoUrl,
  });
}

final class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);
}
