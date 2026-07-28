import '../models/app_error.dart';
import '../models/user_model.dart';
import '../../features/auth/data/session_api.dart';

sealed class AuthState {
  const AuthState();

  bool get isLoading =>
      this is AuthValidating ||
      this is AuthRefreshing ||
      this is AuthLoggingIn ||
      this is AuthLoggingOut;

  bool get isAuthenticated => this is AuthAuthenticated;

  UserModel? get user => this is AuthAuthenticated ? (this as AuthAuthenticated).user : null;

  @override
  String toString() => runtimeType.toString();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthValidating extends AuthState {
  const AuthValidating();
}

class AuthAuthenticated extends AuthState {
  final UserModel user;
  final SessionInfo session;

  const AuthAuthenticated({required this.user, required this.session});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthAuthenticated &&
          runtimeType == other.runtimeType &&
          user == other.user &&
          session == other.session;

  @override
  int get hashCode => user.hashCode ^ session.hashCode;
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthRefreshing extends AuthState {
  const AuthRefreshing();
}

class AuthLoggingIn extends AuthState {
  const AuthLoggingIn();
}

class AuthRequires2FA extends AuthState {
  final String maskedEmail;

  const AuthRequires2FA(this.maskedEmail);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthRequires2FA &&
          runtimeType == other.runtimeType &&
          maskedEmail == other.maskedEmail;

  @override
  int get hashCode => maskedEmail.hashCode;
}

class AuthLoggingOut extends AuthState {
  const AuthLoggingOut();
}

class AuthErrorState extends AuthState {
  final AppError error;

  const AuthErrorState(this.error);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthErrorState &&
          runtimeType == other.runtimeType &&
          error == other.error;

  @override
  int get hashCode => error.hashCode;
}

typedef AuthStateError = AuthErrorState;
