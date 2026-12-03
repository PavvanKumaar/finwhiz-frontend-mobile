import 'dart:async';
import 'package:dio/dio.dart';

import '../models/app_error.dart';
import 'connectivity_service.dart';
import 'token_storage.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required Dio dio,
    required Dio refreshDio,
    TokenStorage? tokenStorage,
    ConnectivityServiceInterface? connectivityService,
  })  : _dio = dio,
        _refreshDio = refreshDio,
        _tokenStorage = tokenStorage ?? TokenStorage.instance,
        _connectivityService = connectivityService;

  final Dio _dio;
  final Dio _refreshDio;
  final TokenStorage _tokenStorage;
  ConnectivityServiceInterface? _connectivityService;

  void setConnectivityService(ConnectivityServiceInterface service) {
    _connectivityService = service;
  }

  static const List<String> _unauthenticatedPaths = [
    '/auth/login',
    '/auth/register',
    '/auth/verify-otp',
    '/auth/resend-otp',
    '/auth/google',
    '/auth/2fa/verify-login',
    '/auth/refresh',
    '/auth/forgot-password',
    '/auth/security-questions/catalog',
  ];

  final _logoutController = StreamController<void>.broadcast();
  Stream<void> get onLogoutStream => _logoutController.stream;

  bool _isUnauthenticatedPath(String path) {
    return _unauthenticatedPaths.any((allowPath) => path.contains(allowPath));
  }

  void _emitLogout() {
    if (!_logoutController.isClosed) {
      _logoutController.add(null);
    }
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (_connectivityService != null && !_connectivityService!.isOnline) {
      return handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
          error: const OfflineError('No internet connection'),
        ),
        // Let PlaceholderFallbackInterceptor turn this into sample data.
        true,
      );
    }

    if (!_isUnauthenticatedPath(options.path)) {
      final token = await _tokenStorage.accessToken;
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    return handler.next(options);
  }

  @override
  void onError(DioException error, ErrorInterceptorHandler handler) async {
    if (error.response?.statusCode != 401 || _isUnauthenticatedPath(error.requestOptions.path)) {
      return handler.next(error);
    }

    // Double 401: If this request was already retried after a refresh
    if (error.requestOptions.extra['is_retry'] == true) {
      await _handleAuthFailure(error, handler);
      return;
    }

    final newToken = await _refreshTokenCoalesced();
    if (newToken == null) {
      await _handleAuthFailure(error, handler);
      return;
    }

    try {
      final retryOptions = error.requestOptions;
      retryOptions.headers['Authorization'] = 'Bearer $newToken';
      retryOptions.extra['is_retry'] = true;
      final response = await _dio.fetch(retryOptions);
      return handler.resolve(response);
    } on DioException catch (retryError) {
      if (retryError.response?.statusCode == 401) {
        await _handleAuthFailure(retryError, handler);
      } else {
        handler.next(retryError);
      }
    } catch (e) {
      await _handleAuthFailure(error, handler);
    }
  }

  Future<void> _handleAuthFailure(DioException error, ErrorInterceptorHandler handler) async {
    await _tokenStorage.clear();
    _emitLogout();
    handler.reject(
      DioException(
        requestOptions: error.requestOptions,
        response: error.response,
        type: DioExceptionType.unknown,
        error: const AuthError(AuthErrorKind.sessionExpired, 'Session expired — please log in again.'),
      ),
    );
  }

  Completer<String?>? _refreshCompleter;

  Future<String?> _refreshTokenCoalesced() {
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    final completer = Completer<String?>();
    _refreshCompleter = completer;

    _doRefresh().then((token) {
      if (!completer.isCompleted) {
        completer.complete(token);
      }
    }).catchError((_) {
      if (!completer.isCompleted) {
        completer.complete(null);
      }
    }).whenComplete(() {
      _refreshCompleter = null;
    });

    return completer.future;
  }

  Future<String?> _doRefresh() async {
    final refreshToken = await _tokenStorage.refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) return null;
    try {
      final response = await _refreshDio.post('/auth/refresh', data: {
        'refresh_token': refreshToken,
      });
      if (response.data != null && response.data is Map) {
        final data = response.data as Map;
        if (data['access_token'] != null && data['refresh_token'] != null) {
          final accessToken = data['access_token'].toString();
          final newRefreshToken = data['refresh_token'].toString();
          await _tokenStorage.saveTokens(
            accessToken: accessToken,
            refreshToken: newRefreshToken,
          );
          return accessToken;
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  void dispose() {
    _logoutController.close();
  }
}
