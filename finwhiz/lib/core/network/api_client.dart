import 'package:dio/dio.dart';

import 'api_config.dart';
import 'token_storage.dart';

/// A user-displayable error surfaced from a failed API call.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

ApiException mapDioError(DioException e) {
  final data = e.response?.data;
  if (data is Map && data['detail'] != null) {
    final detail = data['detail'];
    return ApiException(
      detail is String ? detail : detail.toString(),
      statusCode: e.response?.statusCode,
    );
  }
  if (e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.receiveTimeout ||
      e.type == DioExceptionType.connectionError) {
    return ApiException('Could not reach the server. Check your connection.');
  }
  return ApiException(
    'Something went wrong. Please try again.',
    statusCode: e.response?.statusCode,
  );
}

typedef UnauthenticatedCallback = void Function();

/// Owns the Dio instances for each backend service and handles
/// attaching the JWT access token and transparently refreshing it
/// on a 401 response.
class ApiClient {
  ApiClient._() {
    backend = _buildBackendDio();
    chatbot = _buildPlainDio(ApiConfig.chatbotBaseUrl);
    dataMining = _buildPlainDio(ApiConfig.dataMiningBaseUrl);
  }

  static final ApiClient instance = ApiClient._();

  /// Invoked when a request fails auth and refreshing the token also
  /// fails — the app should treat the user as logged out.
  UnauthenticatedCallback? onUnauthenticated;

  late final Dio backend;
  late final Dio chatbot;
  late final Dio dataMining;

  // Separate, interceptor-free client for the refresh call itself so it
  // can never trigger another 401 -> refresh cycle.
  late final Dio _refreshDio = Dio(BaseOptions(
    baseUrl: ApiConfig.backendBaseUrl,
    connectTimeout: ApiConfig.connectTimeout,
    receiveTimeout: ApiConfig.receiveTimeout,
    headers: {'Content-Type': 'application/json'},
  ));

  Future<String?>? _refreshFuture;

  Dio _buildPlainDio(String baseUrl) {
    return Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: ApiConfig.connectTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
      headers: {'Content-Type': 'application/json'},
    ));
  }

  Dio _buildBackendDio() {
    final dio = _buildPlainDio(ApiConfig.backendBaseUrl);

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await TokenStorage.instance.accessToken;
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final path = error.requestOptions.path;
          final isAuthEndpoint = path.contains('/auth/login') ||
              path.contains('/auth/register') ||
              path.contains('/auth/refresh');

          if (error.response?.statusCode != 401 || isAuthEndpoint) {
            return handler.next(error);
          }

          final newToken = await _refreshAccessToken();
          if (newToken == null) {
            await TokenStorage.instance.clear();
            onUnauthenticated?.call();
            return handler.next(error);
          }

          try {
            final retryOptions = error.requestOptions;
            retryOptions.headers['Authorization'] = 'Bearer $newToken';
            final response = await dio.fetch(retryOptions);
            handler.resolve(response);
          } on DioException catch (retryError) {
            handler.next(retryError);
          }
        },
      ),
    );

    return dio;
  }

  /// Coalesces concurrent 401s into a single refresh call.
  Future<String?> _refreshAccessToken() {
    return _refreshFuture ??= _doRefresh().whenComplete(() {
      _refreshFuture = null;
    });
  }

  Future<String?> _doRefresh() async {
    final refreshToken = await TokenStorage.instance.refreshToken;
    if (refreshToken == null) return null;
    try {
      final response = await _refreshDio.post('/auth/refresh', data: {
        'refresh_token': refreshToken,
      });
      final accessToken = response.data['access_token'] as String;
      final newRefreshToken = response.data['refresh_token'] as String;
      await TokenStorage.instance.saveTokens(
        accessToken: accessToken,
        refreshToken: newRefreshToken,
      );
      return accessToken;
    } catch (_) {
      return null;
    }
  }
}
