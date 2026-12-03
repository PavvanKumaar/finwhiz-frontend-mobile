// lib/core/network/placeholder_interceptors.dart
//
// Lets the app run without a backend. See `lib/core/demo/demo_data.dart`
// for the data itself.
//
//  • [DemoModeInterceptor] — first in every Dio's chain. When the demo
//    account is signed in (or DEMO_MODE is on) it answers every request
//    from [DemoBackend] and nothing reaches the network.
//  • [PlaceholderFallbackInterceptor] — last in every Dio's chain. For a
//    real account, a GET that fails because the server is unreachable
//    (offline, timeout, 5xx) is answered with placeholder data instead of
//    an error. With PLACEHOLDER_ON_EMPTY it also fills empty GET results.

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../demo/demo_data.dart';
import '../models/app_error.dart';
import 'api_config.dart';
import 'token_storage.dart';

/// What the UI needs to know to label sample data honestly.
class PlaceholderStatus {
  PlaceholderStatus._();

  /// True while the demo account (or DEMO_MODE) is in use.
  static final ValueNotifier<bool> demoActive = ValueNotifier(ApiConfig.demoMode);

  /// True while at least one screen is showing placeholder data because
  /// the real backend didn't return anything.
  static final ValueNotifier<bool> showingFallback = ValueNotifier(false);

  static final Set<String> _fallbackPaths = {};

  static void _markFallback(String path) {
    _fallbackPaths.add(path);
    showingFallback.value = true;
  }

  static void _markReal(String path) {
    if (_fallbackPaths.remove(path)) {
      showingFallback.value = _fallbackPaths.isNotEmpty;
    }
  }

  static void clear() {
    _fallbackPaths.clear();
    showingFallback.value = false;
  }
}

String _pathOf(RequestOptions o) {
  var p = o.path;
  final uri = Uri.tryParse(p);
  if (uri != null && uri.hasScheme) p = uri.path;
  final q = p.indexOf("?");
  return q >= 0 ? p.substring(0, q) : p;
}

class DemoModeInterceptor extends Interceptor {
  DemoModeInterceptor({TokenStorage? tokenStorage, DemoBackend? backend})
      : _tokenStorage = tokenStorage ?? TokenStorage.instance,
        _backend = backend ?? DemoBackend.instance;

  final TokenStorage _tokenStorage;
  final DemoBackend _backend;

  Future<bool> _isDemoRequest(RequestOptions options, String path) async {
    if (ApiConfig.demoMode) return true;
    if (path.endsWith('/auth/login')) {
      final data = options.data;
      return data is Map && DemoData.isDemoCredentials(data['email'], data['password']);
    }
    try {
      return await _tokenStorage.accessToken == DemoData.accessToken;
    } catch (_) {
      return false;
    }
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final path = _pathOf(options);
    if (!await _isDemoRequest(options, path)) {
      return handler.next(options);
    }

    PlaceholderStatus.demoActive.value = true;
    // Feels like a network call rather than an instant jump.
    await Future<void>.delayed(const Duration(milliseconds: 250));

    final result = _backend.handle(options.method, path, options.data);

    if (path.endsWith('/auth/logout-all')) {
      _backend.reset();
      PlaceholderStatus.demoActive.value = ApiConfig.demoMode;
    }

    if (result == null) {
      // Unknown endpoint (or "not found", e.g. no emergency fund yet):
      // behave like the backend's 404 so callers take their normal path.
      final response = Response<dynamic>(
        requestOptions: options,
        statusCode: 404,
        data: {'detail': 'Not available in demo mode'},
      );
      return handler.reject(DioException.badResponse(
        statusCode: 404,
        requestOptions: options,
        response: response,
      ));
    }

    final response = Response<dynamic>(
      requestOptions: options,
      statusCode: result.statusCode,
      data: result.data,
      extra: {'placeholder': true},
    );
    if (result.statusCode >= 200 && result.statusCode < 300) {
      return handler.resolve(response);
    }
    return handler.reject(DioException.badResponse(
      statusCode: result.statusCode,
      requestOptions: options,
      response: response,
    ));
  }
}

class PlaceholderFallbackInterceptor extends Interceptor {
  PlaceholderFallbackInterceptor({DemoBackend? backend})
      : _backend = backend ?? DemoBackend.instance;

  final DemoBackend _backend;

  /// Identity/session data is never faked for a real account: showing
  /// someone else's profile would be worse than showing an error.
  static bool _eligible(RequestOptions o) {
    if (o.method.toUpperCase() != 'GET') return false;
    final path = _pathOf(o);
    if (path.contains('/auth/')) {
      return path.endsWith('/auth/security-questions/catalog');
    }
    return true;
  }

  static bool _isUnreachable(DioException e) {
    if (e.error is OfflineError || e.error is NetworkError) return true;
    switch (e.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return true;
      case DioExceptionType.unknown:
        return e.response == null;
      case DioExceptionType.badResponse:
        return (e.response?.statusCode ?? 0) >= 500;
      default:
        return false;
    }
  }

  static bool _isEmpty(Object? data) {
    if (data == null) return true;
    if (data is String) return data.trim().isEmpty;
    if (data is List) return data.isEmpty;
    if (data is Map) {
      if (data.isEmpty) return true;
      if (data['holdings'] is List) return (data['holdings'] as List).isEmpty;
      if (data['categories'] is List) return (data['categories'] as List).isEmpty;
      if (data.containsKey('summary')) {
        final summary = data['summary'];
        return summary is! Map || summary['llm_insights'] == null;
      }
    }
    return false;
  }

  Response<dynamic>? _placeholder(RequestOptions options) {
    final path = _pathOf(options);
    final body = _backend.placeholderFor(path);
    if (body == null) return null;
    debugPrint('[placeholder] serving sample data for GET $path');
    PlaceholderStatus._markFallback(path);
    return Response<dynamic>(
      requestOptions: options,
      statusCode: 200,
      data: body,
      extra: {'placeholder': true},
    );
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final options = response.requestOptions;
    if (response.extra['placeholder'] != true && _eligible(options)) {
      if (ApiConfig.placeholderOnEmpty && _isEmpty(response.data)) {
        final placeholder = _placeholder(options);
        if (placeholder != null) return handler.resolve(placeholder);
      }
      PlaceholderStatus._markReal(_pathOf(options));
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (_eligible(err.requestOptions) && _isUnreachable(err)) {
      final placeholder = _placeholder(err.requestOptions);
      if (placeholder != null) return handler.resolve(placeholder);
    }
    handler.next(err);
  }
}
