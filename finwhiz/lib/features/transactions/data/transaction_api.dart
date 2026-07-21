import 'package:dio/dio.dart';

import '../../../core/models/transaction_model.dart';
import '../../../core/network/api_client.dart';

class TransactionApi {
  Dio get _dio => ApiClient.instance.backend;

  Future<List<TransactionModel>> getTransactions() async {
    try {
      final response = await _dio.get('/transactions');
      return (response.data as List<dynamic>)
          .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  Future<TransactionModel> createTransaction(TransactionModel transaction) async {
    try {
      final response = await _dio.post(
        '/transactions/create',
        data: transaction.toCreateJson(),
      );
      return TransactionModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  Future<List<String>> getCategories() async {
    try {
      final response = await _dio.get('/transactions/categories');
      return List<String>.from(response.data['categories'] as List<dynamic>);
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  /// Returns null if the message doesn't describe a transaction to log
  /// (a question, small talk, etc), per the backend's own judgement.
  Future<ExtractedTransaction?> extractTransaction(String text) async {
    try {
      final response = await _dio.post('/transactions/extract', data: {'text': text});
      final data = response.data as Map<String, dynamic>;
      if (data['is_transaction'] != true) return null;
      return ExtractedTransaction.fromJson(data);
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }
}
