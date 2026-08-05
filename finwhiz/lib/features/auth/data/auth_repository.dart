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

class GoogleLoginResult {
  final AuthSessionPair pair;
  final bool isNewUser;

  const GoogleLoginResult({required this.pair, required this.isNewUser});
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
  /// and returns a full [AuthSessionPair] plus whether the account was new.
  Future<GoogleLoginResult> loginWithOAuth(OAuthProviderConfig config) async {
    // ── 1. Open Google account picker ────────────────────────────────────────
    GoogleSignInAccount? account;
    try {
      account = await _googleSignIn.signIn();
    } catch (e) {
      final msg = e.toString().toLowerCase();
      // Only cancel/dismiss exceptions are silently swallowed — they become
      // GoogleSignInCancelledError so the UI returns to unauthenticated with
      // no error banner. Network and all other errors propagate as ServerError.
      if (msg.contains('cancel') || msg.contains('dismiss')) {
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
    if (idToken == null) {
      throw const ServerError('Google Sign-In did not return an ID token.');
    }

    return loginWithGoogleIdToken(idToken);
  }

  /// Exchanges an already-obtained Google ID token for a real session.
  ///
  /// Used directly by the web rendered-button flow (google_web_button_web.dart),
  /// which obtains its idToken via GoogleSignIn.onCurrentUserChanged rather
  /// than a picker Future — [loginWithOAuth] delegates here too once it has
  /// its own idToken, so both paths share the same backend exchange logic.
  Future<GoogleLoginResult> loginWithGoogleIdToken(String idToken) async {
    // POST /auth/google verifies the token server-side and returns a real
    // access/refresh token pair (TokenStorage is populated as a side effect).
    final tokens = await _authApi.loginWithGoogle(idToken);

    // Fetch the now-authenticated user + session.
    final pair = await validateSession();
    return GoogleLoginResult(pair: pair, isNewUser: tokens.isNewUser);
  }
}
