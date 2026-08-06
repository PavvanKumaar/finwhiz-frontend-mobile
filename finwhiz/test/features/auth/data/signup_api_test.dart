import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:finwhiz/features/auth/data/signup_api.dart';
import 'package:flutter_test/flutter_test.dart';

class _StubHttpClientAdapter implements HttpClientAdapter {
  _StubHttpClientAdapter(this.statusCode, this.responseBody);

  final int statusCode;
  final Map<String, dynamic> responseBody;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      jsonEncode(responseBody),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('AuthApiImpl.sendOtp error mapping', () {
    AuthApiImpl apiWith({required int status, required Map<String, dynamic> body}) {
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost'))
        ..httpClientAdapter = _StubHttpClientAdapter(status, body);
      return AuthApiImpl(dio: dio);
    }

    test('422 from register surfaces the email error, not a password hint', () async {
      // POST /auth/register has no password field — a 422 is Pydantic body
      // validation, so the user must never see a password message here.
      final api = apiWith(status: 422, body: {
        'detail': [
          {
            'loc': ['body', 'email'],
            'msg': 'value is not a valid email address',
            'type': 'value_error',
          },
        ],
      });

      await expectLater(
        () => api.sendOtp(const OtpRequest(email: 'jane@example..com', fullName: 'Jane Doe')),
        throwsA(isA<SignupError>().having(
          (e) => e.message,
          'message',
          'Please enter a valid email address.',
        )),
      );
    });

    test('422 from register falls back to a generic message when body is opaque', () async {
      final api = apiWith(status: 422, body: {'detail': 'unparseable'});

      await expectLater(
        () => api.sendOtp(const OtpRequest(email: 'jane@example.com', fullName: 'Jane Doe')),
        throwsA(isA<SignupError>().having(
          (e) => e.message,
          'message',
          'Please enter a valid email address.',
        )),
      );
    });

    test('400 already registered maps to EmailAlreadyExistsError', () async {
      final api = apiWith(status: 400, body: {'detail': 'Email already registered'});

      await expectLater(
        () => api.sendOtp(const OtpRequest(email: 'jane@example.com', fullName: 'Jane Doe')),
        throwsA(isA<EmailAlreadyExistsError>()),
      );
    });

    test('connection errors map to NetworkUnavailableError', () async {
      final apiWithConnectionError = AuthApiImpl(
        dio: Dio(BaseOptions(baseUrl: 'http://localhost'))
          ..httpClientAdapter = _ThrowingAdapter(),
      );

      await expectLater(
        () => apiWithConnectionError.sendOtp(const OtpRequest(email: 'jane@example.com')),
        throwsA(isA<NetworkUnavailableError>()),
      );
    });
  });
}

class _ThrowingAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    throw DioException.connectionError(
      requestOptions: options,
      reason: 'offline',
    );
  }

  @override
  void close({bool force = false}) {}
}
