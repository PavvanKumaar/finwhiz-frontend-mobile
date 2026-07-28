import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finwhiz/core/models/app_error.dart';
import 'package:finwhiz/core/network/auth_interceptor.dart';
import 'package:finwhiz/core/network/token_storage.dart';

class FakeHttpClientAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions options) handler;
  FakeHttpClientAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  setUpAll(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  group('AuthInterceptor Tests', () {
    late Dio dio;
    late Dio refreshDio;
    late TokenStorage tokenStorage;
    late AuthInterceptor interceptor;

    setUp(() async {
      FlutterSecureStorage.setMockInitialValues({});
      tokenStorage = TokenStorage();
      dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'));
      refreshDio = Dio(BaseOptions(baseUrl: 'https://api.example.com'));
      interceptor = AuthInterceptor(
        dio: dio,
        refreshDio: refreshDio,
        tokenStorage: tokenStorage,
      );
      dio.interceptors.add(interceptor);
    });

    tearDown(() {
      interceptor.dispose();
    });

    test('(a) token attached on authenticated request', () async {
      await tokenStorage.saveTokens(
        accessToken: 'access-123',
        refreshToken: 'refresh-123',
      );

      String? authHeader;
      dio.httpClientAdapter = FakeHttpClientAdapter((options) async {
        authHeader = options.headers['Authorization'] as String?;
        return ResponseBody.fromString(
          jsonEncode({'success': true}),
          200,
          headers: {'content-type': ['application/json']},
        );
      });

      final res = await dio.get('/user/profile');
      expect(res.statusCode, 200);
      expect(authHeader, 'Bearer access-123');
    });

    test('(b) unauthenticated path skips token', () async {
      await tokenStorage.saveTokens(
        accessToken: 'access-123',
        refreshToken: 'refresh-123',
      );

      String? authHeader;
      dio.httpClientAdapter = FakeHttpClientAdapter((options) async {
        authHeader = options.headers['Authorization'] as String?;
        return ResponseBody.fromString(
          jsonEncode({'success': true}),
          200,
          headers: {'content-type': ['application/json']},
        );
      });

      final res = await dio.post('/auth/login', data: {'email': 'test'});
      expect(res.statusCode, 200);
      expect(authHeader, isNull);
    });

    test('(c) 401 triggers refresh then retry', () async {
      await tokenStorage.saveTokens(
        accessToken: 'old-access',
        refreshToken: 'old-refresh',
      );

      int callCount = 0;
      dio.httpClientAdapter = FakeHttpClientAdapter((options) async {
        callCount++;
        final auth = options.headers['Authorization'];
        if (auth == 'Bearer old-access') {
          return ResponseBody.fromString(
            jsonEncode({'detail': 'Token expired'}),
            401,
            headers: {'content-type': ['application/json']},
          );
        } else if (auth == 'Bearer new-access') {
          return ResponseBody.fromString(
            jsonEncode({'data': 'refreshed-data'}),
            200,
            headers: {'content-type': ['application/json']},
          );
        }
        return ResponseBody.fromString('', 500);
      });

      refreshDio.httpClientAdapter = FakeHttpClientAdapter((options) async {
        expect(options.path, '/auth/refresh');
        return ResponseBody.fromString(
          jsonEncode({
            'access_token': 'new-access',
            'refresh_token': 'new-refresh',
          }),
          200,
          headers: {'content-type': ['application/json']},
        );
      });

      final res = await dio.get('/user/data');
      expect(res.statusCode, 200);
      expect(res.data['data'], 'refreshed-data');
      expect(callCount, 2);
      expect(await tokenStorage.accessToken, 'new-access');
      expect(await tokenStorage.refreshToken, 'new-refresh');
    });

    test('(d) double-401 triggers logout', () async {
      await tokenStorage.saveTokens(
        accessToken: 'old-access',
        refreshToken: 'old-refresh',
      );

      bool logoutEmitted = false;
      final sub = interceptor.onLogoutStream.listen((_) {
        logoutEmitted = true;
      });

      dio.httpClientAdapter = FakeHttpClientAdapter((options) async {
        return ResponseBody.fromString(
          jsonEncode({'detail': 'Token expired forever'}),
          401,
          headers: {'content-type': ['application/json']},
        );
      });

      refreshDio.httpClientAdapter = FakeHttpClientAdapter((options) async {
        return ResponseBody.fromString(
          jsonEncode({
            'access_token': 'bad-access',
            'refresh_token': 'bad-refresh',
          }),
          200,
          headers: {'content-type': ['application/json']},
        );
      });

      try {
        await dio.get('/user/data');
        fail('Should have thrown AuthError');
      } on DioException catch (e) {
        expect(e.error, isA<AuthError>());
        expect((e.error as AuthError).kind, AuthErrorKind.sessionExpired);
      }

      expect(logoutEmitted, isTrue);
      expect(await tokenStorage.accessToken, isNull);
      await sub.cancel();
    });

    test('(e) concurrent 401s produce exactly one refresh call', () async {
      await tokenStorage.saveTokens(
        accessToken: 'old-access',
        refreshToken: 'old-refresh',
      );

      int refreshCallCount = 0;
      refreshDio.httpClientAdapter = FakeHttpClientAdapter((options) async {
        refreshCallCount++;
        await Future.delayed(const Duration(milliseconds: 50));
        return ResponseBody.fromString(
          jsonEncode({
            'access_token': 'new-access-coalesced',
            'refresh_token': 'new-refresh-coalesced',
          }),
          200,
          headers: {'content-type': ['application/json']},
        );
      });

      dio.httpClientAdapter = FakeHttpClientAdapter((options) async {
        final auth = options.headers['Authorization'];
        if (auth == 'Bearer old-access') {
          return ResponseBody.fromString(
            jsonEncode({'detail': 'Token expired'}),
            401,
            headers: {'content-type': ['application/json']},
          );
        } else if (auth == 'Bearer new-access-coalesced') {
          return ResponseBody.fromString(
            jsonEncode({'data': 'ok'}),
            200,
            headers: {'content-type': ['application/json']},
          );
        }
        return ResponseBody.fromString('', 500);
      });

      final results = await Future.wait([
        dio.get('/endpoint-1'),
        dio.get('/endpoint-2'),
        dio.get('/endpoint-3'),
      ]);

      expect(results.length, 3);
      for (final res in results) {
        expect(res.statusCode, 200);
        expect(res.data['data'], 'ok');
      }
      expect(refreshCallCount, 1);
      expect(await tokenStorage.accessToken, 'new-access-coalesced');
    });
  });
}
