import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizlet/game_setup_screen.dart';
import 'package:quizlet/home_screen.dart';

void main() {
  testWidgets('Home adapts to a wide screen', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(412, 850);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    final daily = find.text('Daily challenge');
    final streak = find.text('3 days');
    expect(tester.getTopLeft(daily).dy, lessThan(tester.getTopLeft(streak).dy));

    tester.view.physicalSize = const Size(880, 550);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(daily).dy, tester.getTopLeft(streak).dy);
    expect(find.text('Challenge a friend'), findsOneWidget);
    expect(find.text('Question packs'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home opens Game Setup in the chosen player mode', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.tap(find.widgetWithText(ListTile, 'Pass-and-play'));
    await tester.pumpAndSettle();
    expect(find.byType(GameSetupScreen), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));

    final firstPlayer = find.byType(TextFormField).first;
    await tester.ensureVisible(firstPlayer);
    await tester.enterText(firstPlayer, 'Nour');
    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile Info'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(GameSetupScreen), findsOneWidget);
    expect(find.text('Nour'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    await tester.tap(find.widgetWithText(ListTile, 'Solo'));
    await tester.pumpAndSettle();
    expect(find.byType(GameSetupScreen), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
  });

  testWidgets('Back from Profile returns to Home when opened from Home', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile Info'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(GameSetupScreen), findsNothing);
  });

  testWidgets('unfinished Home tiles show a message and stay on Home', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

    await tester.tap(find.text('Challenge a friend'));
    await tester.pumpAndSettle();
    expect(
      find.text('Challenge a friend will be available later.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Question packs'));
    await tester.pumpAndSettle();
    expect(
      find.text('Question packs will be available later.'),
      findsOneWidget,
    );
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
