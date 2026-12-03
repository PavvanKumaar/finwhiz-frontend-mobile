import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:finwhiz/core/demo/demo_data.dart';
import 'package:finwhiz/core/models/tracker_models.dart';
import 'package:finwhiz/core/models/transaction_model.dart';
import 'package:finwhiz/core/models/user_model.dart';
import 'package:finwhiz/core/network/placeholder_interceptors.dart';
import 'package:flutter_test/flutter_test.dart';

/// Simulates a backend that isn't running.
class _UnreachableAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) {
    throw DioException.connectionError(requestOptions: options, reason: 'Connection refused');
  }

  @override
  void close({bool force = false}) {}
}

/// A backend that is up but has nothing for this user.
class _EmptyAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    return ResponseBody.fromString('[]', 200, headers: {
      Headers.contentTypeHeader: ['application/json'],
    });
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late DemoBackend backend;

  setUp(() {
    backend = DemoBackend.instance..reset();
    PlaceholderStatus.clear();
  });

  group('placeholder payloads parse through the real models', () {
    test('user', () {
      final user = UserModel.fromJson(backend.handle('GET', '/auth/me', null)!.data as Map<String, dynamic>);
      expect(user.email, DemoData.email);
      expect(user.securityQuestionsSet, isTrue);
    });

    test('transactions', () {
      final list = (backend.handle('GET', '/transactions', null)!.data as List)
          .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
          .toList();
      expect(list, isNotEmpty);
      expect(list.any((t) => t.debitCredit == 'credit'), isTrue);
    });

    test('loans, fds, stocks, emergency fund', () {
      final loans = (backend.handle('GET', '/loan', null)!.data as List)
          .map((e) => LoanModel.fromJson(e as Map<String, dynamic>));
      final fds = (backend.handle('GET', '/fd', null)!.data as List)
          .map((e) => AssetModel.fromFdJson(e as Map<String, dynamic>));
      final stocks = ((backend.handle('GET', '/stock/performance', null)!.data as Map)['holdings'] as List)
          .map((e) => AssetModel.fromStockPerformanceJson(e as Map<String, dynamic>));
      final contributions = (backend.handle('GET', '/emergency-fund/contributions', null)!.data as List)
          .map((e) => ContributionModel.fromJson(e as Map<String, dynamic>))
          .toList();
      final fund = EmergencyFundModel.fromJson(
        (backend.handle('GET', '/emergency-fund', null)!.data as Map)['fund'] as Map<String, dynamic>,
        contributions,
      );
      expect(loans, hasLength(2));
      expect(fds, hasLength(2));
      expect(stocks, hasLength(4));
      expect(fund.totalSaved, greaterThan(0));
    });
  });

  group('demo writes', () {
    test('created transaction shows up in the list', () {
      final tx = TransactionModel(
        amount: 12.5,
        paidTo: 'Test Cafe',
        debitCredit: 'debit',
        category: 'Food & Dining',
        date: DateTime.now().add(const Duration(days: 1)),
      );
      final created = backend.handle('POST', '/transactions/create', tx.toCreateJson())!;
      final parsed = TransactionModel.fromJson(created.data as Map<String, dynamic>);
      expect(parsed.id, isNotNull);
      final first = (backend.handle('GET', '/transactions', null)!.data as List).first as Map;
      expect(first['paid_to'], 'Test Cafe');
    });

    test('loan payment lowers the balance', () {
      final res = backend.handle('POST', '/loan/1/payment', {'amount_paid': 800})!;
      expect((res.data as Map)['remaining_balance'], 17000.0);
    });

    test('selling more shares than owned is a logical error', () {
      final res = backend.handle('POST', '/stock/sell', {'holding_id': 1, 'quantity': 999, 'sell_price': 1})!;
      expect((res.data as Map)['error'], isNotNull);
    });

    test('demo login returns a token pair', () {
      final res = backend.handle('POST', '/auth/login', {'email': DemoData.email, 'password': DemoData.password})!;
      expect((res.data as Map)['access_token'], DemoData.accessToken);
    });
  });

  test('isDemoCredentials accepts the demo and legacy admin accounts only', () {
    expect(DemoData.isDemoCredentials(' Demo@FinWhiz.app ', DemoData.password), isTrue);
    expect(DemoData.isDemoCredentials('admin@email.com', 'admin123'), isTrue);
    expect(DemoData.isDemoCredentials(DemoData.email, 'wrong'), isFalse);
  });

  group('PlaceholderFallbackInterceptor', () {
    Dio dioWith(HttpClientAdapter adapter) {
      final dio = Dio(BaseOptions(baseUrl: 'http://backend.invalid'))..httpClientAdapter = adapter;
      dio.interceptors.add(PlaceholderFallbackInterceptor());
      return dio;
    }

    test('serves placeholder data when the backend is unreachable', () async {
      final res = await dioWith(_UnreachableAdapter()).get('/transactions');
      expect(res.data, isA<List>());
      expect(res.data as List, isNotEmpty);
      expect(PlaceholderStatus.showingFallback.value, isTrue);
    });

    test('never fakes the signed-in identity', () async {
      expect(
        () => dioWith(_UnreachableAdapter()).get('/auth/me'),
        throwsA(isA<DioException>()),
      );
    });

    test('does not fake writes', () async {
      expect(
        () => dioWith(_UnreachableAdapter()).post('/transactions/create', data: {}),
        throwsA(isA<DioException>()),
      );
    });

    test('keeps a real empty result as-is by default', () async {
      final res = await dioWith(_EmptyAdapter()).get('/transactions');
      expect(res.data, isEmpty);
      expect(PlaceholderStatus.showingFallback.value, isFalse);
    });
  });
}
