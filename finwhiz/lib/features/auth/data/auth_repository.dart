import 'dart:async';

import 'package:google_sign_in/google_sign_in.dart';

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

/// Thrown when the user dismisses the Google account picker without selecting.
/// The [AuthProvider] catches this and returns to [AuthUnauthenticated] silently
/// (no error banner is shown — cancellation is intentional user action).
class GoogleSignInCancelledError implements Exception {
  const GoogleSignInCancelledError();
  @override
  String toString() => 'Google Sign-In was cancelled.';
}

class AuthRepository {
  AuthRepository({
    AuthApi? authApi,
    SessionApiInterface? sessionApi,
    SignupApiInterface? signupApi,
    TokenStorage? tokenStorage,
    GoogleSignIn? googleSignIn,
  })  : _authApi = authApi ?? AuthApi(),
        _sessionApi = sessionApi ?? SessionApiStub(),
        _signupApi = signupApi,
        _tokenStorage = tokenStorage ?? TokenStorage.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn(scopes: ['email', 'profile']);

  final AuthApi _authApi;
  final SessionApiInterface _sessionApi;
  final SignupApiInterface? _signupApi;
  final TokenStorage _tokenStorage;
  final GoogleSignIn _googleSignIn;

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
      await _googleSignIn.signOut();
    } catch (_) {
      // Ignore network errors during logout cleanup
    }
    await _tokenStorage.clear();
  }

  Future<void> logoutAll() async {
    await _sessionApi.revokeAllSessions();
    await _googleSignIn.signOut();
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

  /// Launches the Google account picker and authenticates the user.
  ///
  /// Throws [GoogleSignInCancelledError] if the user dismisses the picker.
  /// Throws [AppError] subtypes for network / auth failures.
  /// On success, calls the backend (or stub) to create/retrieve the user record
  /// and returns a full [AuthSessionPair].
  Future<AuthSessionPair> loginWithOAuth(OAuthProviderConfig config) async {
    // ── 1. Open Google account picker ────────────────────────────────────────
    GoogleSignInAccount? account;
    try {
      account = await _googleSignIn.signIn();
    } catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('cancel') || msg.contains('dismiss') || msg.contains('network_error').toString() == 'false') {
        throw const GoogleSignInCancelledError();
      }
      throw ServerError('Google Sign-In failed: $e');
    }

    // User closed the picker without choosing an account
    if (account == null) {
      throw const GoogleSignInCancelledError();
    }

    // ── 2. Retrieve the ID token for backend submission ───────────────────────
    final auth = await account.authentication;
    final idToken = auth.idToken;

    // ── 3. Send to backend (stub: returns a mock UserModel) ──────────────────
    // When the real backend exists, swap AuthApiStub → RemoteAuthApi which
    // calls POST /auth/google with the idToken and returns real session tokens.
    UserModel user;
    if (_signupApi != null) {
      user = await _signupApi!.signupWithGoogle();
    } else {
      // Minimal fallback: build user from the Google account directly
      user = UserModel(
        id: account.email.hashCode.abs(),
        email: account.email,
        fullName: account.displayName ?? account.email,
        avatarUrl: account.photoUrl,
        totpEnabled: false,
      );
    }

    // ── 4. Retrieve or build a session ───────────────────────────────────────
    final session = await _sessionApi.getSession();
    return AuthSessionPair(user: user, session: session);
  }
}
