import 'package:dio/dio.dart';

import '../../../core/models/tracker_models.dart';
import '../../../core/network/api_client.dart';

class FdApi {
  Dio get _dio => ApiClient.instance.backend;

  Future<List<AssetModel>> getFds() async {
    try {
      final response = await _dio.get('/fd');
      return (response.data as List<dynamic>)
          .map((e) => AssetModel.fromFdJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  Future<void> createFd({
    required String bankName,
    required double principalAmount,
    required double interestRate,
    required int tenureMonths,
    required DateTime startDate,
    required DateTime maturityDate,
    required double maturityAmount,
  }) async {
    try {
      await _dio.post('/fd', data: {
        'bank_name': bankName,
        'principal_amount': principalAmount,
        'interest_rate': interestRate,
        'tenure_months': tenureMonths,
        'start_date': _dateOnly(startDate),
        'maturity_date': _dateOnly(maturityDate),
        'maturity_amount': maturityAmount,
      });
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  String _dateOnly(DateTime date) => date.toIso8601String().split('T').first;
}
