import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';

/// Talks to the backend's `/query-v2`, not the chatbot service directly —
/// the chatbot's `/chat` endpoint expects the caller to already supply the
/// user's transaction data, which the backend fetches server-side.
class ChatApi {
  Dio get _dio => ApiClient.instance.backend;

  Future<String> sendQuery(String query) async {
    try {
      final response = await _dio.post('/query-v2', data: {'query': query});
      final data = response.data as Map<String, dynamic>;
      if (data['error'] != null) {
        throw ApiException(data['error'].toString());
      }
      return data['response'] as String? ?? '';
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }
}
