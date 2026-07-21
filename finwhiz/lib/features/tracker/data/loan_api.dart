import 'package:dio/dio.dart';

import '../../../core/models/tracker_models.dart';
import '../../../core/network/api_client.dart';

class LoanApi {
  Dio get _dio => ApiClient.instance.backend;

  Future<List<LoanModel>> getLoans() async {
    try {
      final response = await _dio.get('/loan');
      return (response.data as List<dynamic>)
          .map((e) => LoanModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  Future<LoanModel> createLoan({
    required String loanName,
    required double principalAmount,
    required double interestRate,
    required int tenureMonths,
    required double emiAmount,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final response = await _dio.post('/loan', data: {
        'loan_name': loanName,
        'principal_amount': principalAmount,
        'interest_rate': interestRate,
        'tenure_months': tenureMonths,
        'emi_amount': emiAmount,
        'start_date': _dateOnly(startDate),
        'end_date': _dateOnly(endDate),
      });
      return LoanModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  /// Returns the loan's new `remaining_balance` after the payment.
  Future<double> payLoan({
    required int loanId,
    required double amountPaid,
    String? remarks,
  }) async {
    try {
      final response = await _dio.post('/loan/$loanId/payment', data: {
        'payment_date': _dateOnly(DateTime.now()),
        'amount_paid': amountPaid,
        if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
      });
      return (response.data['remaining_balance'] as num).toDouble();
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  String _dateOnly(DateTime date) => date.toIso8601String().split('T').first;
}
