import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizlet/game_settings.dart';
import 'package:quizlet/trivia_api.dart';

const settings = GameSettings(
  category: 'History',
  difficulty: 'Easy',
  questionCount: 5,
  playerNames: [],
);

void main() {
  test(
    'sends the selected filters and decodes the question and answers',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.path, '/api.php');
            expect(options.queryParameters, {
              'amount': 5,
              'category': 23,
              'difficulty': 'easy',
              'type': 'multiple',
              'encode': 'url3986',
            });
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'response_code': 0,
                  'results': [
                    {
                      'question': 'Which%20city%20is%20Egypt%27s%20capital%3F',
                      'correct_answer': 'Cairo',
                      'incorrect_answers': ['New%20York', 'Rome', 'Paris'],
                    },
                  ],
                },
              ),
            );
          },
        ),
      );

      final result = (await TriviaApi(
        dio: dio,
      ).fetchQuestions(settings)).single;
      expect(result.text, 'Which city is Egypt\'s capital?');
      expect(result.correctAnswer, 'Cairo');
      expect(
        result.answers,
        unorderedEquals(['Cairo', 'New York', 'Rome', 'Paris']),
      );
    },
  );

  test('gives a useful message when there are too few questions', () async {
    final dio = Dio();
    addTearDown(dio.close);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {'response_code': 1, 'results': []},
            ),
          );
        },
      ),
    );

    await expectLater(
      TriviaApi(dio: dio).fetchQuestions(settings),
      throwsA(
        isA<TriviaException>().having(
          (error) => error.message,
          'message',
          contains('choose fewer questions'),
        ),
      ),
    );
  });
}
