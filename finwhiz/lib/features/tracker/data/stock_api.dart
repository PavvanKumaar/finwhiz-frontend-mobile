import 'package:dio/dio.dart';

import '../../../core/models/tracker_models.dart';
import '../../../core/network/api_client.dart';

class StockApi {
  Dio get _dio => ApiClient.instance.backend;

  Future<List<AssetModel>> getHoldingsPerformance() async {
    try {
      final response = await _dio.get('/stock/performance');
      final holdings = (response.data as Map<String, dynamic>)['holdings'] as List<dynamic>? ?? [];
      return holdings
          .map((e) => AssetModel.fromStockPerformanceJson(e as Map<String, dynamic>))
          // A fully-sold holding is kept server-side (quantity 0) to
          // preserve its transaction history — hide it from the portfolio.
          .where((asset) => (asset.quantity ?? 0) > 0)
          .toList();
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  /// There's no portfolio-management UI in the app, so a single default
  /// portfolio is created (once) the first time the user buys a stock.
  Future<int> ensureDefaultPortfolio() async {
    try {
      final response = await _dio.get('/stock/portfolio');
      final portfolios = response.data as List<dynamic>;
      if (portfolios.isNotEmpty) {
        return (portfolios.first as Map<String, dynamic>)['id'] as int;
      }
      final created = await _dio.post('/stock/portfolio', data: {
        'portfolio_name': 'My Portfolio',
      });
      return (created.data as Map<String, dynamic>)['id'] as int;
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  /// The backend returns 200 with an `error` key on logical failures (e.g.
  /// "Not enough shares") rather than a non-2xx status, so that has to be
  /// checked explicitly.
  Future<void> sell({
    required int holdingId,
    required double quantity,
    required double sellPrice,
  }) async {
    try {
      final response = await _dio.post('/stock/sell', data: {
        'holding_id': holdingId,
        'quantity': quantity,
        'sell_price': sellPrice,
      });
      final data = response.data as Map<String, dynamic>;
      if (data['error'] != null) {
        throw ApiException(data['error'].toString());
      }
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  Future<void> buy({
    required int portfolioId,
    required String stockSymbol,
    required String stockName,
    required double quantity,
    required double buyPrice,
    String? sector,
  }) async {
    try {
      await _dio.post('/stock/buy', data: {
        'portfolio_id': portfolioId,
        'stock_symbol': stockSymbol,
        'stock_name': stockName,
        'quantity': quantity,
        'buy_price': buyPrice,
        if (sector != null && sector.isNotEmpty) 'sector': sector,
      });
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }
}
