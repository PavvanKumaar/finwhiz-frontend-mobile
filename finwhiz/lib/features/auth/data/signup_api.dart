// lib/features/auth/data/signup_api.dart
//
// Backend-agnostic signup contract.
// Swap [AuthApiStub] → a real [AuthApiImpl] at the DI/provider binding site
// (main.dart) — no changes needed in signup_page.dart, otp_popup.dart, or
// google_signup_button.dart once the real backend exists.

import 'dart:io' show SocketException;

import 'package:dio/dio.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/models/user_model.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/token_storage.dart';

// ---------------------------------------------------------------------------
// §1.1  Request / Response models
// ---------------------------------------------------------------------------

class OtpRequest {
  const OtpRequest({required this.email, this.fullName});
  final String email;
  // Backend registration is pending-registration-based: creating the OTP
  // *is* the registration call, so it needs the full name up front. The
  // password is deliberately NOT included — it's set only after OTP
  // verification via setPassword() (POST /auth/me/password).
  final String? fullName;
}

class OtpVerifyRequest {
  const OtpVerifyRequest({required this.email, required this.code});
  final String email;
  final String code;
  // No password here — the backend's verify-otp call creates the user AND
  // issues a session (access + refresh tokens) in its response, so the
  // client is authenticated immediately after verification. The password is
  // set afterwards via setPassword() (POST /auth/me/password).
}

class OtpVerifyResponse {
  const OtpVerifyResponse({
    required this.verified,
    this.accessToken,
    this.refreshToken,
  });
  final bool verified;
  final String? accessToken; // session access token returned by verify-otp
  final String? refreshToken; // session refresh token returned by verify-otp
}

class GoogleAuthResult {
  const GoogleAuthResult({required this.user, required this.isNewUser});
  final UserModel user;
  // True only when the backend just created this account — callers use it
  // to decide whether to route into profile completion or straight home.
  final bool isNewUser;
}

class SignupRequest {
  const SignupRequest({
    required this.email,
    this.fullName,
    this.otpToken,
  });
  final String email;
  final String? fullName;
  final String? otpToken; // verification token from verifyOtp()
}

// ---------------------------------------------------------------------------
// §1.3  Explicit error types
// ---------------------------------------------------------------------------

/// Base class for all signup-specific errors.
sealed class SignupError implements Exception {
  const SignupError(this.message);
  final String message;
  @override
  String toString() => message;
}

class OtpExpiredError extends SignupError {
  const OtpExpiredError() : super('The verification code has expired. Please request a new one.');
}

class OtpInvalidError extends SignupError {
  const OtpInvalidError() : super('Incorrect verification code. Please try again.');
}

class NetworkUnavailableError extends SignupError {
  const NetworkUnavailableError() : super('No internet connection. Please check your network and try again.');
}

class EmailAlreadyExistsError extends SignupError {
  const EmailAlreadyExistsError() : super('An account with this email already exists. Please log in.');
}

class WeakPasswordError extends SignupError {
  const WeakPasswordError() : super('Password must be at least 8 characters long.');
}

// ---------------------------------------------------------------------------
// §1.1  Abstract interface
// ---------------------------------------------------------------------------

/// Abstract interface for all signup-related API operations.
/// [SignupProvider] depends only on this — never on a concrete class.
abstract class SignupApiInterface {
  /// Send a 6-digit OTP to [email].
  Future<void> sendOtp(OtpRequest request);

  /// Re-send a 6-digit OTP for an *already-pending* registration.
  ///
  /// Distinct from [sendOtp]: the backend's pending-registration model means
  /// calling POST /auth/register a second time for the same (still pending)
  /// email is rejected as "already registered" — resending uses its own
  /// POST /auth/resend-otp endpoint instead.
  Future<void> resendOtp(String email);

  /// Verify the 6-digit OTP entered by the user.
  /// Throws [OtpExpiredError] or [OtpInvalidError] on failure.
  Future<OtpVerifyResponse> verifyOtp(OtpVerifyRequest request);

  /// Set a password for the currently-authenticated user.
  ///
  /// Called from the post-verification "Create Password" step — the account
  /// already exists (created by [verifyOtp]); this fills in its password.
  /// Requires the session tokens issued by [verifyOtp].
  /// Throws [WeakPasswordError] on validation failure.
  Future<void> setPassword(String password);

  /// Create an account after email verification.
  /// Throws [EmailAlreadyExistsError], [WeakPasswordError], etc. on failure.
  Future<UserModel> signupWithEmail(SignupRequest request);

  /// OAuth signup via Google — email is pre-verified, bypasses OTP.
  /// Returns the created/existing user plus whether the account was new.
  Future<GoogleAuthResult> signupWithGoogle();

  /// Exchanges an already-obtained Google ID token for a session.
  ///
  /// Used by the web rendered-button flow (google_web_button_web.dart),
  /// which obtains its idToken via GoogleSignIn.onCurrentUserChanged rather
  /// than [signupWithGoogle]'s picker Future — [signupWithGoogle] delegates
  /// here too once it has its own idToken, so both paths share this logic.
  Future<GoogleAuthResult> exchangeGoogleIdToken(String idToken);
}

// ---------------------------------------------------------------------------
// AuthApiImpl — real backend, wired against the pending-registration +
// email-OTP flow implemented in app/controllers/auth_controller.py:
//   sendOtp()      -> POST /auth/register     (creates the pending row + emails the code)
//   verifyOtp()    -> POST /auth/verify-otp   (creates the real user + issues a session,
//                                               returning access/refresh tokens in the response)
//   setPassword()  -> POST /auth/me/password  (sets the password for the authenticated user)
//   signupWithEmail() -> GET /auth/me         (registration is already complete by this
//                                               point; this just returns the current user)
// ---------------------------------------------------------------------------

class _GenericSignupError extends SignupError {
  const _GenericSignupError(super.message);
}

class AuthApiImpl implements SignupApiInterface {
  AuthApiImpl({Dio? dio, TokenStorage? tokenStorage})
      : _dio = dio ?? ApiClient.instance.backend,
        _tokenStorage = tokenStorage ?? TokenStorage.instance;

  final Dio _dio;
  final TokenStorage _tokenStorage;

  @override
  Future<void> sendOtp(OtpRequest request) async {
    try {
      await _dio.post('/auth/register', data: {
        'email': request.email,
        if (request.fullName != null && request.fullName!.isNotEmpty)
          'full_name': request.fullName,
      });
    } on DioException catch (e) {
      throw _mapRegisterError(e);
    }
  }

  @override
  Future<void> resendOtp(String email) async {
    try {
      await _dio.post('/auth/resend-otp', data: {'email': email});
    } on DioException catch (e) {
      throw _mapResendError(e);
    }
  }

  @override
  Future<OtpVerifyResponse> verifyOtp(OtpVerifyRequest request) async {
    try {
      final response = await _dio.post('/auth/verify-otp', data: {
        'email': request.email,
        'code': request.code,
      });
      final data = response.data as Map<String, dynamic>;
      final accessToken = data['access_token'] as String?;
      final refreshToken = data['refresh_token'] as String?;
      if (accessToken != null && refreshToken != null) {
        await _tokenStorage.saveTokens(
          accessToken: accessToken,
          refreshToken: refreshToken,
        );
      }
      return OtpVerifyResponse(
        verified: true,
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
    } on DioException catch (e) {
      throw _mapVerifyError(e);
    }
  }

  @override
  Future<void> setPassword(String password) async {
    try {
      await _dio.post('/auth/me/password', data: {'password': password});
    } on DioException catch (e) {
      throw _mapPasswordSetError(e);
    }
  }

  @override
  Future<UserModel> signupWithEmail(SignupRequest request) async {
    try {
      final response = await _dio.get('/auth/me');
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<GoogleAuthResult> signupWithGoogle() async {
    final googleSignIn = GoogleSignIn(scopes: const ['email', 'profile']);
    final account = await googleSignIn.signIn();
    if (account == null) {
      throw const _GenericSignupError('Google sign-in was cancelled.');
    }
    final auth = await account.authentication;
    final idToken = auth.idToken;
    if (idToken == null) {
      throw const _GenericSignupError('Google sign-in did not return an ID token.');
    }

    return exchangeGoogleIdToken(idToken);
  }

  @override
  Future<GoogleAuthResult> exchangeGoogleIdToken(String idToken) async {
    bool isNewUser = false;
    try {
      final response = await _dio.post('/auth/google', data: {'id_token': idToken});
      final data = response.data as Map<String, dynamic>;
      final accessToken = data['access_token'] as String?;
      final refreshToken = data['refresh_token'] as String?;
      isNewUser = data['is_new_user'] as bool? ?? false;
      if (accessToken != null && refreshToken != null) {
        await _tokenStorage.saveTokens(accessToken: accessToken, refreshToken: refreshToken);
      }
    } on DioException catch (e) {
      throw _mapGoogleError(e);
    }

    final meResponse = await _dio.get('/auth/me');
    final user = UserModel.fromJson(meResponse.data as Map<String, dynamic>);
    return GoogleAuthResult(user: user, isNewUser: isNewUser);
  }

  SignupError _mapGoogleError(DioException e) {
    if (e.type == DioExceptionType.connectionError || e.error is SocketException) {
      return const NetworkUnavailableError();
    }
    if (e.response?.statusCode == 409) {
      return const EmailAlreadyExistsError();
    }
    return _GenericSignupError(_detailOf(e) ?? 'Google sign-in failed. Please try again.');
  }

  SignupError _mapResendError(DioException e) {
    if (e.type == DioExceptionType.connectionError || e.error is SocketException) {
      return const NetworkUnavailableError();
    }
    final detail = _detailOf(e)?.toLowerCase() ?? '';
    if (detail.contains('no pending registration')) {
      // Only reachable if the original OTP already expired server-side
      // (its pending row gets deleted on expiry) — the user needs to
      // restart signup rather than resend.
      return const OtpExpiredError();
    }
    return _GenericSignupError(_detailOf(e) ?? 'Failed to resend the code. Please try again.');
  }

  SignupError _mapRegisterError(DioException e) {
    if (e.type == DioExceptionType.connectionError || e.error is SocketException) {
      return const NetworkUnavailableError();
    }
    final status = e.response?.statusCode;
    final detail = _detailOf(e)?.toLowerCase() ?? '';
    if (status == 400 && detail.contains('already registered')) {
      return const EmailAlreadyExistsError();
    }
    if (status == 422) {
      // POST /auth/register collects only email + full_name — there is no
      // password to be "weak" here. A 422 is Pydantic body-validation (e.g.
      // an email that slipped past the loose client regex but fails EmailStr),
      // so surface the real problem instead of a misleading password hint.
      return _GenericSignupError(
        _validationMessageOf(e) ?? 'Please enter a valid email address.',
      );
    }
    return _GenericSignupError(_detailOf(e) ?? 'Registration failed. Please try again.');
  }

  SignupError _mapVerifyError(DioException e) {
    if (e.type == DioExceptionType.connectionError || e.error is SocketException) {
      return const NetworkUnavailableError();
    }
    final detail = _detailOf(e)?.toLowerCase() ?? '';
    // Both "Code expired" and "Too many incorrect attempts" (429, once
    // OTP_ATTEMPT_LIMIT is hit) mean the same thing to the user: this code
    // is dead, no amount of re-entering digits will work — they must tap
    // Resend. Only a plain wrong digit-string falls through to OtpInvalidError.
    if (detail.contains('expired') || detail.contains('too many')) {
      return const OtpExpiredError();
    }
    if (detail.contains('invalid')) {
      return const OtpInvalidError();
    }
    return _GenericSignupError(_detailOf(e) ?? 'Verification failed. Please try again.');
  }

  SignupError _mapPasswordSetError(DioException e) {
    if (e.type == DioExceptionType.connectionError || e.error is SocketException) {
      return const NetworkUnavailableError();
    }
    if (e.response?.statusCode == 422) {
      return const WeakPasswordError();
    }
    return _GenericSignupError(_detailOf(e) ?? 'Failed to set your password. Please try again.');
  }

  String? _detailOf(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['detail'] != null) return data['detail'].toString();
    return null;
  }

  /// Pulls a human-readable message from FastAPI/Pydantic's standard 422 body
  /// (`{"detail": [{"loc": [...], "msg": "..."}, ...]}`). Returns null when the
  /// body isn't the expected shape so callers can supply a friendlier default.
  String? _validationMessageOf(DioException e) {
    final data = e.response?.data;
    if (data is! Map) return null;
    final detail = data['detail'];
    if (detail is! List) return null;
    for (final item in detail) {
      if (item is! Map) continue;
      final msg = item['msg']?.toString();
      if (msg == null || msg.isEmpty) continue;
      final loc = item['loc'];
      final locStr = loc is List
          ? loc.map((x) => x.toString()).join('.')
          : loc?.toString() ?? '';
      // Keep the wording consistent with the client-side check in
      // signup_step_identity.dart for a bad email address.
      if (locStr.contains('email')) return 'Please enter a valid email address.';
      return msg;
    }
    return null;
  }
}

// ---------------------------------------------------------------------------
// §1.4  AuthApiStub — simulated latency + canned responses
// ---------------------------------------------------------------------------

/// Stub implementation used until the real backend exists.
///
/// Behaviour (configurable for tests):
///   - [sendOtp]: succeeds after 800ms
///   - [verifyOtp]: code "123456" always succeeds; anything else → OtpInvalidError
///   - [setPassword]: succeeds after 600ms for passwords ≥ 8 chars; else → WeakPasswordError
///   - [signupWithEmail]: succeeds after 1s and returns a fake UserModel
///   - [signupWithGoogle]: succeeds after 800ms and returns a fake UserModel
///
/// To simulate failures, construct with [simulateOtpExpired] or
/// [simulateNetworkError].
class AuthApiStub implements SignupApiInterface {
  const AuthApiStub({
    this.simulateOtpExpired = false,
    this.simulateNetworkError = false,
    this.validOtpCode = '123456',
  });

  final bool simulateOtpExpired;
  final bool simulateNetworkError;
  final String validOtpCode;

  @override
  Future<void> sendOtp(OtpRequest request) async {
    await _delay(800);
    if (simulateNetworkError) throw const NetworkUnavailableError();
    // In stub mode: OTP is always "123456" — just succeeds.
  }

  @override
  Future<void> resendOtp(String email) async {
    await _delay(800);
    if (simulateNetworkError) throw const NetworkUnavailableError();
  }

  @override
  Future<OtpVerifyResponse> verifyOtp(OtpVerifyRequest request) async {
    await _delay(600);
    if (simulateNetworkError) throw const NetworkUnavailableError();
    if (simulateOtpExpired) throw const OtpExpiredError();
    if (request.code != validOtpCode) throw const OtpInvalidError();
    return const OtpVerifyResponse(
      verified: true,
      accessToken: 'stub-otp-access-token',
      refreshToken: 'stub-otp-refresh-token',
    );
  }

  @override
  Future<void> setPassword(String password) async {
    await _delay(600);
    if (simulateNetworkError) throw const NetworkUnavailableError();
    if (password.length < 8) throw const WeakPasswordError();
  }

  @override
  Future<UserModel> signupWithEmail(SignupRequest request) async {
    await _delay(1000);
    if (simulateNetworkError) throw const NetworkUnavailableError();
    return UserModel(
      id: DateTime.now().millisecondsSinceEpoch,
      email: request.email,
      fullName: request.fullName ?? '',
    );
  }

  @override
  Future<GoogleAuthResult> signupWithGoogle() async {
    await _delay(800);
    if (simulateNetworkError) throw const NetworkUnavailableError();
    return GoogleAuthResult(
      user: UserModel(
        id: DateTime.now().millisecondsSinceEpoch,
        email: 'google.user@gmail.com',
        fullName: 'Google User',
      ),
      isNewUser: true,
    );
  }

  @override
  Future<GoogleAuthResult> exchangeGoogleIdToken(String idToken) async {
    await _delay(800);
    if (simulateNetworkError) throw const NetworkUnavailableError();
    return GoogleAuthResult(
      user: UserModel(
        id: DateTime.now().millisecondsSinceEpoch,
        email: 'google.user@gmail.com',
        fullName: 'Google User',
      ),
      isNewUser: true,
    );
  }

  static Future<void> _delay(int ms) => Future.delayed(Duration(milliseconds: ms));
}
