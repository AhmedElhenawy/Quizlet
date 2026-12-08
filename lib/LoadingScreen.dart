import 'package:flutter/material.dart';

import 'LoginScreen.dart';
import 'app_brand.dart';

class Loadingscreen extends StatelessWidget {
  const Loadingscreen({super.key});

  void _openLogin(BuildContext context) {
    if (!context.mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => const Loginscreen(),
        transitionDuration: const Duration(milliseconds: 220),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 600;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 26,
              children: [
                AppBrand(size: wide ? 144 : 116),
                SizedBox(
                  width: 116,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 1400),
                    onEnd: () => _openLogin(context),
                    builder: (_, progress, _) => LinearProgressIndicator(
                      value: progress,
                      minHeight: 5,
                      color: theme.colorScheme.primary,
                      backgroundColor: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(4),
                      semanticsLabel: 'Loading Quizlet',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
