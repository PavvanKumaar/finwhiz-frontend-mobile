import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';

/// Talks to the `data_mining` service. Its endpoints require an analysis
/// to have already been run (`POST /api/run-apriori` etc.), which this app
/// never triggers, so callers should treat "no analysis yet" (404/empty)
/// as a normal, expected state rather than an error.
class InsightsApi {
  Dio get _dio => ApiClient.instance.dataMining;

  Future<String?> getLatestInsight() async {
    try {
      final response = await _dio.get('/api/latest-analysis');
      final data = response.data as Map<String, dynamic>;
      final summary = data['summary'] as Map<String, dynamic>?;
      return summary?['llm_insights'] as String?;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }
}
