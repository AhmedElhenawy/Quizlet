import 'package:flutter/material.dart';
import 'LoadingScreen.dart';
import 'package:json_theme/json_theme.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:provider/provider.dart';

import 'app_settings.dart';
import 'app_spacing.dart';
import 'profile_view_model.dart';
import 'quiz_notifications.dart';
import 'score_sync_controller.dart';

Future<ThemeData> _loadTheme(String name) async {
  final json = await rootBundle.loadString('assets/themes/${name}_theme.json');
  final theme = ThemeDecoder.decodeThemeData(jsonDecode(json))!;
  const gaps = AppSpacing();
  return theme.copyWith(
    extensions: [...theme.extensions.values, gaps],
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        padding: EdgeInsets.all(gaps.tiny),
        selectedBackgroundColor: theme.colorScheme.primary,
        selectedForegroundColor: theme.colorScheme.onPrimary,
      ),
    ),
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final lightTheme = await _loadTheme('light');
  final darkTheme = await _loadTheme('dark');

  final settings = await AppSettings.load();
  try {
    await QuizNotifications.instance.initialize();
  } catch (error) {
    debugPrint('Could not start notifications: $error');
  }
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(create: (_) => ProfileViewModel()),
        ChangeNotifierProvider(create: (_) => ScoreSyncController()),
      ],
      child: MyApp(darkTheme: darkTheme, lightTheme: lightTheme),
    ),
  );
}

class MyApp extends StatelessWidget {
  final ThemeData darkTheme;
  final ThemeData lightTheme;
  const MyApp({super.key, required this.darkTheme, required this.lightTheme});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quizlet',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: context.select((AppSettings settings) => settings.theme),
      home: const Loadingscreen(),
    );
  }
}

//TODO: use this in the other screens to set the title correctly
/*
import 'package:flutter/services.dart';

void setAppTitle(String title, BuildContext context) {
  SystemChrome.setApplicationSwitcherDescription(
    ApplicationSwitcherDescription(
      label: title,
      primaryColor: Theme.of(context).primaryColor.value,
    ),
  );
}
 */

//TODO: found this near package for simple speach to text for flutter, try it out in milestone 2 https://pub.dev/packages/speech_to_text
