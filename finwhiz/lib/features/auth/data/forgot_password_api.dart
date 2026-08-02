// lib/features/auth/data/forgot_password_api.dart
//
// Backend flow (auth_controller.py): POST /auth/forgot-password (sends OTP)
// -> POST /auth/forgot-password/verify-otp (returns a bearer reset_token) ->
// [if has_security_questions] GET .../security-questions + POST
// .../verify-security-answers -> POST /auth/forgot-password/reset.
// Kept as its own error hierarchy (not reusing SignupError) since this is a
// distinct flow, but styled identically for consistency.

import 'dart:io' show SocketException;

import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import 'security_questions_api.dart';

class ForgotPasswordOtpVerifyResult {
  const ForgotPasswordOtpVerifyResult({required this.resetToken, required this.hasSecurityQuestions});
  final String resetToken;
  final bool hasSecurityQuestions;
}

sealed class ForgotPasswordError implements Exception {
  const ForgotPasswordError(this.message);
  final String message;
  @override
  String toString() => message;
}

class OtpExpiredError extends ForgotPasswordError {
  const OtpExpiredError() : super('The verification code has expired. Please request a new one.');
}

class OtpInvalidError extends ForgotPasswordError {
  const OtpInvalidError() : super('Incorrect verification code. Please try again.');
}

class NetworkUnavailableError extends ForgotPasswordError {
  const NetworkUnavailableError() : super('No internet connection. Please check your network and try again.');
}

class GoogleAccountError extends ForgotPasswordError {
  const GoogleAccountError() : super('This account uses Google Sign-In. Please log in with Google.');
}

class SecurityAnswersIncorrectError extends ForgotPasswordError {
  const SecurityAnswersIncorrectError([String? message]) : super(message ?? 'One or more answers are incorrect.');
}

class ResetSessionExpiredError extends ForgotPasswordError {
  const ResetSessionExpiredError() : super('This password reset session has expired. Please start again.');
}

class _GenericForgotPasswordError extends ForgotPasswordError {
  const _GenericForgotPasswordError(super.message);
}

abstract class ForgotPasswordApiInterface {
  Future<void> requestOtp(String email);
  Future<void> resendOtp(String email);
  Future<ForgotPasswordOtpVerifyResult> verifyOtp(String email, String code);
  Future<List<SecurityQuestionPrompt>> getSecurityQuestions(String resetToken);
  Future<void> verifySecurityAnswers(String resetToken, List<SecurityQuestionAnswer> answers);
  Future<void> resetPassword(String resetToken, String newPassword);
}

class ForgotPasswordApiImpl implements ForgotPasswordApiInterface {
  ForgotPasswordApiImpl({Dio? dio}) : _dio = dio ?? ApiClient.instance.backend;

  final Dio _dio;

  @override
  Future<void> requestOtp(String email) async {
    try {
      await _dio.post('/auth/forgot-password', data: {'email': email});
    } on DioException catch (e) {
      throw _mapRequestError(e);
    }
  }

  @override
  Future<void> resendOtp(String email) async {
    try {
      await _dio.post('/auth/forgot-password/resend-otp', data: {'email': email});
    } on DioException catch (e) {
      throw _mapRequestError(e);
    }
  }

  @override
  Future<ForgotPasswordOtpVerifyResult> verifyOtp(String email, String code) async {
    try {
      final response = await _dio.post('/auth/forgot-password/verify-otp', data: {
        'email': email,
        'code': code,
      });
      final data = response.data as Map<String, dynamic>;
      return ForgotPasswordOtpVerifyResult(
        resetToken: data['reset_token'] as String,
        hasSecurityQuestions: data['has_security_questions'] as bool? ?? false,
      );
    } on DioException catch (e) {
      throw _mapVerifyOtpError(e);
    }
  }

  @override
  Future<List<SecurityQuestionPrompt>> getSecurityQuestions(String resetToken) async {
    try {
      final response = await _dio.get('/auth/forgot-password/security-questions',
          queryParameters: {'reset_token': resetToken});
      final data = response.data as Map<String, dynamic>;
      final list = data['questions'] as List;
      return list
          .whereType<Map>()
          .map((item) => SecurityQuestionPrompt.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } on DioException catch (e) {
      throw _mapSessionError(e);
    }
  }

  @override
  Future<void> verifySecurityAnswers(String resetToken, List<SecurityQuestionAnswer> answers) async {
    try {
      await _dio.post('/auth/forgot-password/verify-security-answers', data: {
        'reset_token': resetToken,
        'answers': answers.map((a) => a.toJson()).toList(),
      });
    } on DioException catch (e) {
      throw _mapSecurityAnswersError(e);
    }
  }

  @override
  Future<void> resetPassword(String resetToken, String newPassword) async {
    try {
      await _dio.post('/auth/forgot-password/reset', data: {
        'reset_token': resetToken,
        'new_password': newPassword,
      });
    } on DioException catch (e) {
      throw _mapSessionError(e);
    }
  }

  ForgotPasswordError _mapRequestError(DioException e) {
    if (e.type == DioExceptionType.connectionError || e.error is SocketException) {
      return const NetworkUnavailableError();
    }
    final detail = _detailOf(e)?.toLowerCase() ?? '';
    if (detail.contains('google sign-in')) {
      return const GoogleAccountError();
    }
    return _GenericForgotPasswordError(_detailOf(e) ?? 'Something went wrong. Please try again.');
  }

  ForgotPasswordError _mapVerifyOtpError(DioException e) {
    if (e.type == DioExceptionType.connectionError || e.error is SocketException) {
      return const NetworkUnavailableError();
    }
    final detail = _detailOf(e)?.toLowerCase() ?? '';
    if (detail.contains('expired') || detail.contains('too many')) {
      return const OtpExpiredError();
    }
    if (detail.contains('invalid')) {
      return const OtpInvalidError();
    }
    return _GenericForgotPasswordError(_detailOf(e) ?? 'Verification failed. Please try again.');
  }

  ForgotPasswordError _mapSecurityAnswersError(DioException e) {
    if (e.type == DioExceptionType.connectionError || e.error is SocketException) {
      return const NetworkUnavailableError();
    }
    final status = e.response?.statusCode;
    if (status == 401) {
      return const ResetSessionExpiredError();
    }
    return SecurityAnswersIncorrectError(_detailOf(e));
  }

  ForgotPasswordError _mapSessionError(DioException e) {
    if (e.type == DioExceptionType.connectionError || e.error is SocketException) {
      return const NetworkUnavailableError();
    }
    if (e.response?.statusCode == 401) {
      return const ResetSessionExpiredError();
    }
    return _GenericForgotPasswordError(_detailOf(e) ?? 'Something went wrong. Please try again.');
  }

  String? _detailOf(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['detail'] != null) return data['detail'].toString();
    return null;
  }
}
