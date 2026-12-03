import 'dart:io';
import 'package:dio/dio.dart';

import '../models/app_error.dart';
import 'api_config.dart';
import 'auth_interceptor.dart';
import 'placeholder_interceptors.dart';

@Deprecated('Use ServerError or AppError instead')
typedef ApiException = ServerError;

AppError mapDioError(DioException e) {
  if (e.error is AppError) {
    return e.error as AppError;
  }
  if (e.error is SocketException || e.type == DioExceptionType.connectionError) {
    return const OfflineError();
  }
  if (e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.receiveTimeout ||
      e.type == DioExceptionType.sendTimeout) {
    return const NetworkError();
  }

  final statusCode = e.response?.statusCode;
  final data = e.response?.data;

  String? detailString;
  if (data is Map) {
    if (data['detail'] != null) {
      final d = data['detail'];
      if (d is List) {
        final errors = d.whereType<Map>().map((item) => FieldError.fromJson(Map<String, dynamic>.from(item))).toList();
        if (errors.isNotEmpty) {
          return ValidationError(errors);
        }
      } else if (d is Map) {
        final errors = [FieldError.fromJson(Map<String, dynamic>.from(d))];
        return ValidationError(errors);
      }
      detailString = d is String ? d : d.toString();
    } else if (data['errors'] != null && data['errors'] is List) {
      final errors = (data['errors'] as List).whereType<Map>().map((item) => FieldError.fromJson(Map<String, dynamic>.from(item))).toList();
      if (errors.isNotEmpty) {
        return ValidationError(errors);
      }
    } else if (data['message'] != null) {
      final m = data['message'];
      detailString = m is String ? m : m.toString();
    }
  } else if (data is String) {
    detailString = data;
  }

  if (statusCode == 401) {
    final lower = (detailString ?? '').toLowerCase();
    if (lower.contains('expired') || lower.contains('token')) {
      return AuthError(AuthErrorKind.sessionExpired, detailString);
    } else if (lower.contains('locked')) {
      return AuthError(AuthErrorKind.accountLocked, detailString);
    } else {
      return AuthError(AuthErrorKind.invalidCredentials, detailString);
    }
  }

  if (statusCode == 403 || statusCode == 423) {
    final lower = (detailString ?? '').toLowerCase();
    if (lower.contains('locked')) {
      return AuthError(AuthErrorKind.accountLocked, detailString);
    }
  }

  if (statusCode == 422 || statusCode == 400) {
    if (detailString != null && detailString.isNotEmpty) {
      return ValidationError(const [], detailString);
    }
  }

  return ServerError(
    detailString,
    statusCode: statusCode,
  );
}

/// Owns the Dio instances for each backend service and handles
/// attaching the JWT access token and transparently refreshing it
/// on a 401 response.
class ApiClient {
  ApiClient._() {
    chatbot = _buildPlainDio(ApiConfig.chatbotBaseUrl);
    dataMining = _buildPlainDio(ApiConfig.dataMiningBaseUrl);
    backend = _buildBackendDio();
  }

  static final ApiClient instance = ApiClient._();

  late final Dio backend;
  late final Dio chatbot;
  late final Dio dataMining;
  late final AuthInterceptor authInterceptor;

  Stream<void> get onLogoutStream => authInterceptor.onLogoutStream;

  // Separate, interceptor-free client for the refresh call itself so it
  // can never trigger another 401 -> refresh cycle.
  late final Dio _refreshDio = Dio(BaseOptions(
    baseUrl: ApiConfig.backendBaseUrl,
    connectTimeout: ApiConfig.connectTimeout,
    receiveTimeout: ApiConfig.receiveTimeout,
    headers: {'Content-Type': 'application/json'},
  ));

  Dio _buildPlainDio(String baseUrl) {
    final dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: ApiConfig.connectTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
      headers: {'Content-Type': 'application/json'},
    ));
    // Order matters: demo answers before anything else runs; the
    // placeholder fallback sees errors only after auth/refresh gave up.
    dio.interceptors.add(DemoModeInterceptor());
    dio.interceptors.add(PlaceholderFallbackInterceptor());
    return dio;
  }

  Dio _buildBackendDio() {
    final dio = Dio(BaseOptions(
      baseUrl: ApiConfig.backendBaseUrl,
      connectTimeout: ApiConfig.connectTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
      headers: {'Content-Type': 'application/json'},
    ));
    authInterceptor = AuthInterceptor(
      dio: dio,
      refreshDio: _refreshDio,
    );
    dio.interceptors.add(DemoModeInterceptor());
    dio.interceptors.add(authInterceptor);
    dio.interceptors.add(PlaceholderFallbackInterceptor());

    return dio;
  }
}
