import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizlet/game_settings.dart';
import 'package:quizlet/question_screen.dart';
import 'package:quizlet/sample_questions.dart';
import 'package:quizlet/trivia_api.dart';

const settings = GameSettings(
  category: 'History',
  difficulty: 'Easy',
  questionCount: 5,
  playerNames: ['Nour', 'Lina'],
);

void main() {
  testWidgets(
    'keeps the timer across rotation and advances to the next player',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(412, 850);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          home: QuestionScreen(
            settings: settings,
            loadQuestions: (_) async => sampleQuestions,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final firstAnswer = find.text('A. Mars');
      final secondAnswer = find.text('B. Jupiter');
      expect(
        tester.getTopLeft(firstAnswer).dy,
        lessThan(tester.getTopLeft(secondAnswer).dy),
      );
      await tester.pump(const Duration(seconds: 3));

      tester.view.physicalSize = const Size(880, 550);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(firstAnswer).dy,
        tester.getTopLeft(secondAnswer).dy,
      );
      expect(find.text('17s left'), findsOneWidget);
      expect(find.text('Nour’s turn'), findsOneWidget);

      final lifeline = find.text('50/50');
      await tester.ensureVisible(lifeline);
      await tester.tap(lifeline);
      await tester.pumpAndSettle();
      expect(secondAnswer, findsOneWidget);
      final wrongAnswers = ['A. Mars', 'C. Venus', 'D. Earth'];
      expect(
        wrongAnswers.where((answer) => find.text(answer).evaluate().isNotEmpty),
        hasLength(1),
      );
      await tester.ensureVisible(secondAnswer);
      final time = tester.widget<Text>(find.textContaining('s left')).data!;
      final seconds = int.parse(time.split('s').first);
      await tester.tap(secondAnswer);
      await tester.pumpAndSettle();
      expect(find.text('Score ${10 + seconds}'), findsOneWidget);

      final next = find.text('Next question');
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('Lina’s turn'), findsOneWidget);
      expect(find.text('Score 0'), findsOneWidget);
    },
  );

  testWidgets(
    'offers a sample round after a failed request and handles timeout',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: QuestionScreen(
            settings: settings,
            loadQuestions: (_) async =>
                throw const TriviaException('No matches for these settings.'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('No matches for these settings.'), findsOneWidget);

      await tester.tap(find.text('Play a 5-question sample round'));
      await tester.pumpAndSettle();
      expect(find.text('Question 1 of 5'), findsOneWidget);

      await tester.pump(const Duration(seconds: 20));
      await tester.pumpAndSettle();
      expect(find.text('Time’s up · Correct answer: Jupiter'), findsOneWidget);
      expect(find.text('Score 0'), findsOneWidget);
    },
  );
}
