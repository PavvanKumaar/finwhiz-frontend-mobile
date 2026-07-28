import 'package:dio/dio.dart';

class MockAdminInterceptor extends Interceptor {
  static const mockToken = 'mock-admin-token';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.path.contains('/auth/login')) {
      final data = options.data;
      if (data is Map && data['email'] == 'admin@email.com' && data['password'] == 'admin123') {
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: {
            'tokens': {
              'access_token': mockToken,
              'refresh_token': 'mock-admin-refresh',
            }
          },
        ));
      }
    }

    final authHeader = options.headers['Authorization'] as String?;
    final isMockUser = authHeader != null && authHeader.contains(mockToken);

    if (isMockUser) {
      if (options.path.contains('/auth/me')) {
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: {
            'id': 999,
            'email': 'admin@email.com',
            'full_name': 'Admin User',
            'avatar_url': null,
            'totp_enabled': false,
          },
        ));
      }

      if (options.path.contains('/auth/session') && !options.path.contains('sessions')) {
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: {
            'id': 'mock-session-1',
            'ip': '127.0.0.1',
            'user_agent': 'Mock Agent',
            'created_at': DateTime.now().toIso8601String(),
            'last_active': DateTime.now().toIso8601String(),
            'is_current': true,
          },
        ));
      }

      if (options.path.contains('/auth/sessions')) {
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: [],
        ));
      }

      if (options.path.contains('/transactions') && !options.path.contains('categories') && !options.path.contains('extract')) {
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: [
            {
              'id': 1,
              'date': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
              'merchant': 'Mock Merchant A',
              'amount': 150.0,
              'status': 'completed',
            },
            {
              'id': 2,
              'date': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
              'merchant': 'Mock Grocery Store',
              'amount': 45.5,
              'status': 'completed',
            }
          ],
        ));
      }

      if (options.path.contains('/transactions/categories')) {
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: ['Groceries', 'Transport', 'Utilities', 'Entertainment'],
        ));
      }

      if (options.path.contains('/emergency-fund') && !options.path.contains('contributions')) {
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: {
            'id': 1,
            'target_amount': 20000.0,
            'current_amount': 12500.0,
          },
        ));
      }

      if (options.path.contains('/emergency-fund/contributions')) {
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: [
            {
              'id': 1,
              'amount': 1000.0,
              'date': DateTime.now().subtract(const Duration(days: 10)).toIso8601String(),
            }
          ],
        ));
      }

      if (options.path.contains('/loan')) {
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: [
            {
              'id': 1,
              'name': 'Mock Car Loan',
              'principal': 25000.0,
              'interest_rate': 4.5,
              'outstanding_balance': 18000.0,
            }
          ],
        ));
      }

      if (options.path.contains('/fd')) {
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: [
            {
              'id': 1,
              'bank': 'Mock Bank',
              'principal': 10000.0,
              'interest_rate': 6.5,
              'maturity_date': DateTime.now().add(const Duration(days: 365)).toIso8601String(),
            }
          ],
        ));
      }

      if (options.path.contains('/api/latest-analysis')) {
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: {
            'insights': 'You have been managing your mock finances very well!'
          },
        ));
      }
      
      if (options.path.contains('/stock/performance') || options.path.contains('/stock/portfolio')) {
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: [], // Returning empty list for stocks to keep it simple, or mock data if required.
        ));
      }
      
      // Default mock fallback for other potential endpoints
      if (options.method == 'GET') {
         return handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: [],
         ));
      }
    }

    return handler.next(options);
  }
}
