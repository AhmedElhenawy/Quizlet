import 'package:dio/dio.dart';

import 'game_settings.dart';
import 'trivia_question.dart';

class TriviaApi {
  TriviaApi({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://opentdb.com',
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 8),
            ),
          );

  final Dio _dio;

  static const _categoryIds = {
    'General Knowledge': 9,
    'Science': 17,
    'Geography': 22,
    'History': 23,
  };

  Future<List<TriviaQuestion>> fetchQuestions(GameSettings settings) async {
    final category = _categoryIds[settings.category];
    final response = await _dio.get<Map<String, dynamic>>(
      '/api.php',
      queryParameters: {
        'amount': settings.questionCount,
        if (category != null) 'category': category,
        if (settings.difficulty != 'Any difficulty')
          'difficulty': settings.difficulty.toLowerCase(),
        'type': 'multiple',
        'encode': 'url3986',
      },
      options: Options(
        validateStatus: (status) => status == 200 || status == 429,
      ),
    );

    final data = response.data;
    final code = data?['response_code'];
    if (response.statusCode == 429 || code == 5) {
      throw const TriviaException(
        'Too many requests. Wait a few seconds and try again.',
      );
    }
    if (code == 1) {
      throw const TriviaException(
        'There are too few questions for those settings. '
        'Go back and choose fewer questions or a different filter.',
      );
    }
    final results = data?['results'];
    if (code != 0 || results is! List || results.isEmpty) {
      throw const TriviaException('No questions could be loaded.');
    }
    return [
      for (final result in results)
        TriviaQuestion.fromJson(result as Map<String, dynamic>),
    ];
  }
}

class TriviaException implements Exception {
  const TriviaException(this.message);

  final String message;
}
