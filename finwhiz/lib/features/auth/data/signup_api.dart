// lib/features/auth/data/signup_api.dart
//
// Backend-agnostic signup contract.
// Swap [AuthApiStub] → a real [AuthApiImpl] at the DI/provider binding site
// (main.dart) — no changes needed in signup_page.dart, otp_popup.dart, or
// google_signup_button.dart once the real backend exists.

import '../../../core/models/user_model.dart';

// ---------------------------------------------------------------------------
// §1.1  Request / Response models
// ---------------------------------------------------------------------------

class OtpRequest {
  const OtpRequest({required this.email});
  final String email;
}

class OtpVerifyRequest {
  const OtpVerifyRequest({required this.email, required this.code});
  final String email;
  final String code;
}

class OtpVerifyResponse {
  const OtpVerifyResponse({required this.verified, this.token});
  final bool verified;
  final String? token; // session token returned by real backend
}

class SignupRequest {
  const SignupRequest({
    required this.email,
    required this.password,
    this.fullName,
    this.otpToken,
  });
  final String email;
  final String password;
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

  /// Verify the 6-digit OTP entered by the user.
  /// Throws [OtpExpiredError] or [OtpInvalidError] on failure.
  Future<OtpVerifyResponse> verifyOtp(OtpVerifyRequest request);

  /// Create an account after email verification.
  /// Throws [EmailAlreadyExistsError], [WeakPasswordError], etc. on failure.
  Future<UserModel> signupWithEmail(SignupRequest request);

  /// OAuth signup via Google — email is pre-verified, bypasses OTP.
  /// Returns the created/existing [UserModel].
  Future<UserModel> signupWithGoogle();
}

// ---------------------------------------------------------------------------
// §1.4  AuthApiStub — simulated latency + canned responses
// ---------------------------------------------------------------------------

/// Stub implementation used until the real backend exists.
///
/// Behaviour (configurable for tests):
///   - [sendOtp]: succeeds after 800ms
///   - [verifyOtp]: code "123456" always succeeds; anything else → OtpInvalidError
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
  Future<OtpVerifyResponse> verifyOtp(OtpVerifyRequest request) async {
    await _delay(600);
    if (simulateNetworkError) throw const NetworkUnavailableError();
    if (simulateOtpExpired) throw const OtpExpiredError();
    if (request.code != validOtpCode) throw const OtpInvalidError();
    return const OtpVerifyResponse(verified: true, token: 'stub-otp-token');
  }

  @override
  Future<UserModel> signupWithEmail(SignupRequest request) async {
    await _delay(1000);
    if (simulateNetworkError) throw const NetworkUnavailableError();
    if (request.password.length < 8) throw const WeakPasswordError();
    return UserModel(
      id: DateTime.now().millisecondsSinceEpoch,
      email: request.email,
      fullName: request.fullName ?? '',
    );
  }

  @override
  Future<UserModel> signupWithGoogle() async {
    await _delay(800);
    if (simulateNetworkError) throw const NetworkUnavailableError();
    return UserModel(
      id: DateTime.now().millisecondsSinceEpoch,
      email: 'google.user@gmail.com',
      fullName: 'Google User',
    );
  }

  static Future<void> _delay(int ms) => Future.delayed(Duration(milliseconds: ms));
}
