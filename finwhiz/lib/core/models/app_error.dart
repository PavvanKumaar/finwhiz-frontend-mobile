import 'package:flutter/foundation.dart';

enum AuthErrorKind {
  invalidCredentials,
  sessionExpired,
  accountLocked,
  oauthCancelled,
  oauthFailed,
}

class FieldError {
  final String field;
  final String message;

  const FieldError({required this.field, required this.message});

  factory FieldError.fromJson(Map<String, dynamic> json) {
    var fieldVal = json['field'] ?? json['loc'];
    String fieldStr = '';
    if (fieldVal is List) {
      fieldStr = fieldVal.map((e) => e.toString()).join('.');
    } else if (fieldVal != null) {
      fieldStr = fieldVal.toString();
    }
    return FieldError(
      field: fieldStr,
      message: json['message']?.toString() ?? json['msg']?.toString() ?? '',
    );
  }

  @override
  String toString() => '$field: $message';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FieldError && runtimeType == other.runtimeType && field == other.field && message == other.message;

  @override
  int get hashCode => field.hashCode ^ message.hashCode;
}

sealed class AppError implements Exception {
  const AppError();

  String get userMessage;
  bool get isRetryable;

  @override
  String toString() => userMessage;
}

class NetworkError extends AppError {
  final String message;

  const NetworkError([this.message = 'Could not reach the server. Check your connection.']);

  @override
  String get userMessage => message;

  @override
  bool get isRetryable => true;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NetworkError && runtimeType == other.runtimeType && message == other.message;

  @override
  int get hashCode => message.hashCode;
}

class OfflineError extends AppError {
  final String message;

  const OfflineError([this.message = 'Could not reach the server. Check your connection.']);

  @override
  String get userMessage => message;

  @override
  bool get isRetryable => true;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OfflineError && runtimeType == other.runtimeType && message == other.message;

  @override
  int get hashCode => message.hashCode;
}

class AuthError extends AppError {
  final AuthErrorKind kind;
  final String? customMessage;

  const AuthError(this.kind, [this.customMessage]);

  @override
  String get userMessage {
    if (customMessage != null && customMessage!.isNotEmpty) return customMessage!;
    switch (kind) {
      case AuthErrorKind.invalidCredentials:
        return 'Incorrect email or password.';
      case AuthErrorKind.sessionExpired:
        return 'Session expired — please log in again.';
      case AuthErrorKind.accountLocked:
        return 'Account locked due to too many failed attempts.';
      case AuthErrorKind.oauthCancelled:
        return 'Sign-in was cancelled.';
      case AuthErrorKind.oauthFailed:
        return 'Failed to sign in with provider. Please try again.';
    }
  }

  @override
  bool get isRetryable => false;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthError && runtimeType == other.runtimeType && kind == other.kind && customMessage == other.customMessage;

  @override
  int get hashCode => kind.hashCode ^ customMessage.hashCode;
}

class ValidationError extends AppError {
  final List<FieldError> errors;
  final String? defaultMessage;

  const ValidationError(this.errors, [this.defaultMessage]);

  @override
  String get userMessage {
    if (errors.isNotEmpty) {
      return errors.map((e) => e.message).where((msg) => msg.isNotEmpty).join('\n');
    }
    return defaultMessage ?? 'Invalid input. Please check your entries.';
  }

  @override
  bool get isRetryable => false;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ValidationError && runtimeType == other.runtimeType && listEquals(errors, other.errors) && defaultMessage == other.defaultMessage;

  @override
  int get hashCode => Object.hashAll(errors) ^ defaultMessage.hashCode;
}

class ServerError extends AppError {
  final String? detail;
  final int? statusCode;

  const ServerError(this.detail, {this.statusCode});

  String get message => userMessage;

  @override
  String get userMessage => detail != null && detail!.isNotEmpty ? detail! : 'Something went wrong. Please try again.';

  @override
  bool get isRetryable => statusCode != null && statusCode! >= 500 && statusCode! < 600;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ServerError && runtimeType == other.runtimeType && statusCode == other.statusCode && detail == other.detail;

  @override
  int get hashCode => statusCode.hashCode ^ detail.hashCode;
}
