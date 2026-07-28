import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finwhiz/core/models/app_error.dart';
import 'package:finwhiz/core/network/api_client.dart';

void main() {
  group('AppError and mapDioError', () {
    test('NetworkError round-trips from connectionTimeout', () {
      final dioError = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionTimeout,
      );
      final appError = mapDioError(dioError);
      expect(appError, isA<NetworkError>());
      expect(appError.isRetryable, isTrue);
      expect(appError.userMessage, 'Could not reach the server. Check your connection.');
    });

    test('OfflineError round-trips from SocketException or connectionError', () {
      final dioError = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionError,
        error: const SocketException('No internet'),
      );
      final appError = mapDioError(dioError);
      expect(appError, isA<OfflineError>());
      expect(appError.isRetryable, isTrue);
    });

    test('AuthError round-trips from 401 responses', () {
      final dioError = DioException(
        requestOptions: RequestOptions(path: '/test'),
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 401,
          data: {'detail': 'Invalid credentials'},
        ),
      );
      final appError = mapDioError(dioError);
      expect(appError, isA<AuthError>());
      final authError = appError as AuthError;
      expect(authError.kind, AuthErrorKind.invalidCredentials);
      expect(authError.isRetryable, isFalse);
      expect(authError.userMessage, 'Invalid credentials');

      // Test default enum message when no custom detail
      const defaultAuthError = AuthError(AuthErrorKind.invalidCredentials);
      expect(defaultAuthError.userMessage, 'Incorrect email or password.');
    });

    test('AuthError sessionExpired from 401 with expired detail', () {
      final dioError = DioException(
        requestOptions: RequestOptions(path: '/test'),
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 401,
          data: {'detail': 'Token has expired'},
        ),
      );
      final appError = mapDioError(dioError);
      expect(appError, isA<AuthError>());
      expect((appError as AuthError).kind, AuthErrorKind.sessionExpired);
    });

    test('ValidationError round-trips from 422 with list of errors', () {
      final dioError = DioException(
        requestOptions: RequestOptions(path: '/test'),
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 422,
          data: {
            'detail': [
              {'loc': ['body', 'email'], 'msg': 'Invalid email'},
              {'loc': ['body', 'password'], 'msg': 'Too short'},
            ]
          },
        ),
      );
      final appError = mapDioError(dioError);
      expect(appError, isA<ValidationError>());
      final valError = appError as ValidationError;
      expect(valError.isRetryable, isFalse);
      expect(valError.errors.length, 2);
      expect(valError.errors[0].field, 'body.email');
      expect(valError.errors[1].field, 'body.password');
      expect(valError.userMessage, 'Invalid email\nToo short');
    });

    test('ServerError round-trips from 500 response', () {
      final dioError = DioException(
        requestOptions: RequestOptions(path: '/test'),
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 500,
          data: {'detail': 'Internal database error'},
        ),
      );
      final appError = mapDioError(dioError);
      expect(appError, isA<ServerError>());
      final serverError = appError as ServerError;
      expect(serverError.isRetryable, isTrue);
      expect(serverError.statusCode, 500);
      expect(serverError.userMessage, 'Internal database error');
    });

    test('ApiException is a deprecated alias for ServerError', () {
      // Verify existing usages of ApiException compile and function properly
      const error = ApiException('Old error message', statusCode: 502);
      expect(error, isA<ServerError>());
      expect(error.isRetryable, isTrue);
      expect(error.message, 'Old error message');
      expect(error.toString(), 'Old error message');
    });
  });
}
