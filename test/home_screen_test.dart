import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizlet/LoginScreen.dart';
import 'package:quizlet/home_screen.dart';

void main() {
  testWidgets('demo sign-in opens Home and Home adapts to a wide screen', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(412, 850);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: LoginForm())),
    );
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'setup@example.com');
    await tester.enterText(fields.at(1), 'gamepass123');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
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

  testWidgets('Home opens Game Setup with the chosen player mode', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

    await tester.tap(find.widgetWithText(ListTile, 'Pass-and-play'));
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsNWidgets(2));

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Solo'));
    await tester.pumpAndSettle();
    expect(find.text('Game Setup'), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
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
