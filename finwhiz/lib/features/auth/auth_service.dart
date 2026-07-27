import 'package:flutter/foundation.dart';

@immutable
class AuthResult {
  final bool success;
  final String? errorMessage;
  final String? displayName;
  final String? email;
  final String? photoUrl;
  final String? idToken;

  const AuthResult({
    required this.success,
    this.errorMessage,
    this.displayName,
    this.email,
    this.photoUrl,
    this.idToken,
  });

  factory AuthResult.success({
    String? displayName,
    String? email,
    String? photoUrl,
    String? idToken,
  }) {
    return AuthResult(
      success: true,
      displayName: displayName,
      email: email,
      photoUrl: photoUrl,
      idToken: idToken,
    );
  }

  factory AuthResult.failure(String errorMessage) {
    return AuthResult(
      success: false,
      errorMessage: errorMessage,
    );
  }
}

class AuthService extends ChangeNotifier {
  String? _idToken;
  String? _displayName;
  String? _email;
  String? _photoUrl;

  String? get idToken => _idToken;
  String? get displayName => _displayName;
  String? get email => _email;
  String? get photoUrl => _photoUrl;
  bool get isAuthenticated => _idToken != null;

  Future<AuthResult> signInWithGoogle({
    required String idToken,
    String? displayName,
    String? email,
    String? photoUrl,
  }) async {
    _idToken = idToken;
    _displayName = displayName;
    _email = email;
    _photoUrl = photoUrl;
    notifyListeners();

    return AuthResult.success(
      displayName: displayName,
      email: email,
      photoUrl: photoUrl,
      idToken: idToken,
    );
  }

  Future<AuthResult> signInWithEmail({
    required String email,
    required String password,
  }) async {
    // TODO: Implement actual email/password authentication with backend API.
    // For now, return a mock success result.
    return AuthResult.success(
      email: email,
    );
  }

  Future<void> signOut() async {
    _idToken = null;
    _displayName = null;
    _email = null;
    _photoUrl = null;
    notifyListeners();
  }
}
