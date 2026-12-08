import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizlet/LoadingScreen.dart';
import 'package:quizlet/LoginScreen.dart';
import 'package:quizlet/main.dart';
import 'package:quizlet/app_brand.dart';

void main() {
  testWidgets('fills the splash bar and opens the existing login', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(412, 850);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    final dark = ThemeData.dark();
    await tester.pumpWidget(
      MyApp(lightTheme: ThemeData.light(), darkTheme: dark),
    );
    expect(find.byType(Loadingscreen), findsOneWidget);
    expect(find.text('Quizlet'), findsOneWidget);
    final progress = find.byType(LinearProgressIndicator);
    expect(tester.widget<LinearProgressIndicator>(progress).value, 0);
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      dark.colorScheme.surface,
    );
    expect(tester.widget<AppBrand>(find.byType(AppBrand)).size, 116);

    await tester.pump(const Duration(milliseconds: 500));
    expect(
      tester.widget<LinearProgressIndicator>(progress).value,
      inExclusiveRange(0, 1),
    );
    tester.view.physicalSize = const Size(880, 520);
    await tester.pump();
    expect(tester.widget<AppBrand>(find.byType(AppBrand)).size, 144);

    await tester.pump(const Duration(milliseconds: 950));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(Loginscreen), findsOneWidget);
    final loginImage = tester.widget<Image>(find.byType(Image));
    expect(loginImage.image, const AssetImage('assets/images/logo.gif'));
    expect(find.text('Sign in'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
