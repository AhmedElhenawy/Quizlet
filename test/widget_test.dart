import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizlet/game_setup_screen.dart';

void main() {
  testWidgets('starts a solo quiz with the selected question settings', (
    tester,
  ) async {
    GameSettings? submitted;
    await tester.pumpWidget(
      MaterialApp(
        home: GameSetupScreen(onStart: (settings) => submitted = settings),
      ),
    );

    await tester.tap(find.text('Any category'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Science').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Start quiz'));
    await tester.tap(find.text('Start quiz'));

    expect(submitted?.category, 'Science');
    expect(submitted?.questionCount, 10);
    expect(submitted?.playerNames, isEmpty);
  });

  testWidgets('keeps player names after rotation and rejects duplicates', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(412, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    GameSettings? submitted;
    await tester.pumpWidget(
      MaterialApp(
        home: GameSetupScreen(onStart: (settings) => submitted = settings),
      ),
    );
    await tester.ensureVisible(find.text('Pass-and-play'));
    await tester.tap(find.text('Pass-and-play'));
    await tester.pumpAndSettle();

    final names = find.byType(TextFormField);
    await tester.ensureVisible(names.first);
    await tester.enterText(names.first, 'Nour');
    await tester.ensureVisible(names.last);
    await tester.enterText(names.last, 'nour');

    tester.view.physicalSize = const Size(900, 550);
    await tester.pumpAndSettle();
    expect(find.text('Nour'), findsOneWidget);
    expect(find.text('nour'), findsOneWidget);

    final start = find.text('Start quiz');
    await tester.ensureVisible(start);
    await tester.tap(start);
    await tester.pumpAndSettle();
    expect(find.text('Use a different name'), findsNWidgets(2));
    expect(submitted, isNull);

    await tester.ensureVisible(names.last);
    await tester.enterText(names.last, 'Lina');
    await tester.ensureVisible(start);
    await tester.tap(start);
    await tester.pumpAndSettle();
    expect(submitted?.playerNames, ['Nour', 'Lina']);
    expect(tester.takeException(), isNull);
  });
}
