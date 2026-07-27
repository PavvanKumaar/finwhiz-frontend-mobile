import 'package:dio/dio.dart';

import '../../../core/models/tracker_models.dart';
import '../../../core/network/api_client.dart';

class EmergencyFundApi {
  Dio get _dio => ApiClient.instance.backend;

  /// Returns null if the user hasn't created a fund yet (backend 404s).
  Future<EmergencyFundModel?> getFund() async {
    try {
      final results = await Future.wait([
        _dio.get('/emergency-fund'),
        _dio.get('/emergency-fund/contributions'),
      ]);
      final fundJson = (results[0].data as Map<String, dynamic>)['fund'] as Map<String, dynamic>;
      final contributions = (results[1].data as List<dynamic>)
          .map((e) => ContributionModel.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      return EmergencyFundModel.fromJson(fundJson, contributions);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      throw mapDioError(e);
    }
  }

  Future<EmergencyFundModel> createFund({
    required double targetAmount,
    required double monthlyExpense,
  }) async {
    try {
      final response = await _dio.post('/emergency-fund', data: {
        'target_amount': targetAmount,
        'monthly_expense': monthlyExpense,
      });
      return EmergencyFundModel.fromJson(response.data as Map<String, dynamic>, const []);
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  Future<void> addContribution({required double amount, String? notes}) async {
    try {
      await _dio.post('/emergency-fund/contribution', data: {
        'amount': amount,
        'contribution_date': DateTime.now().toIso8601String().split('T').first,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      });
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }
}
