// lib/features/auth/data/security_questions_api.dart
//
// Used both by the signup wizard's Security Questions step and the
// post-login "secure your account" prompt for existing users — both
// contexts already hold an access token by the time this is called.

import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';

class SecurityQuestionPrompt {
  const SecurityQuestionPrompt({required this.questionId, required this.prompt});
  final String questionId;
  final String prompt;

  factory SecurityQuestionPrompt.fromJson(Map<String, dynamic> json) {
    return SecurityQuestionPrompt(
      questionId: json['question_id'] as String,
      prompt: json['prompt'] as String,
    );
  }
}

class SecurityQuestionAnswer {
  const SecurityQuestionAnswer({required this.questionId, required this.answer});
  final String questionId;
  final String answer;

  Map<String, dynamic> toJson() => {'question_id': questionId, 'answer': answer};
}

abstract class SecurityQuestionsApiInterface {
  Future<List<SecurityQuestionPrompt>> getCatalog();
  Future<void> setupQuestions(List<SecurityQuestionAnswer> questions);
}

class SecurityQuestionsApiImpl implements SecurityQuestionsApiInterface {
  SecurityQuestionsApiImpl({Dio? dio}) : _dio = dio ?? ApiClient.instance.backend;

  final Dio _dio;

  @override
  Future<List<SecurityQuestionPrompt>> getCatalog() async {
    try {
      final response = await _dio.get('/auth/security-questions/catalog');
      final data = response.data as Map<String, dynamic>;
      final list = data['questions'] as List;
      return list
          .whereType<Map>()
          .map((item) => SecurityQuestionPrompt.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<void> setupQuestions(List<SecurityQuestionAnswer> questions) async {
    try {
      await _dio.post('/auth/security-questions', data: {
        'questions': questions.map((q) => q.toJson()).toList(),
      });
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }
}
