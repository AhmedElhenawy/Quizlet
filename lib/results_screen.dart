import 'package:flutter/material.dart';

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Results & Review')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth >= 680) {
                    return const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 16,
                      children: [
                        SizedBox(width: 260, child: _ScoreCard()),
                        Expanded(child: _AnswerReview()),
                      ],
                    );
                  }

                  return const Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 20,
                    children: [_ScoreCard(), _AnswerReview()],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final ink = colors.onPrimaryContainer;

    return Card(
      margin: EdgeInsets.zero,
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Row(
              spacing: 12,
              children: [
                CircleAvatar(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  child: const Icon(Icons.emoji_events_outlined),
                ),
                Expanded(
                  child: Text(
                    'Sample round',
                    style: theme.textTheme.titleMedium?.copyWith(color: ink),
                  ),
                ),
              ],
            ),
            Text(
              'Final score',
              style: theme.textTheme.labelLarge?.copyWith(color: ink),
            ),
            Text.rich(
              TextSpan(
                text: '61',
                children: [
                  TextSpan(
                    text: ' pts',
                    style: theme.textTheme.titleMedium?.copyWith(color: ink),
                  ),
                ],
              ),
              style: theme.textTheme.displayMedium?.copyWith(color: ink),
            ),
            LinearProgressIndicator(
              value: 3 / 5,
              color: colors.primary,
              backgroundColor: colors.surface,
              borderRadius: const BorderRadius.all(Radius.circular(8)),
              semanticsLabel: '3 of 5 answers correct',
            ),
            Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                Text(
                  '3 of 5 correct',
                  style: theme.textTheme.bodyMedium?.copyWith(color: ink),
                ),
                Text(
                  '58s total',
                  style: theme.textTheme.bodyMedium?.copyWith(color: ink),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AnswerReview extends StatelessWidget {
  const _AnswerReview();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text('Answer review', style: Theme.of(context).textTheme.titleLarge),
        // Sample results for the MS1 layout.
        const _ReviewCard(
          question: '1. Which planet is the largest in our solar system?',
          answer: 'Jupiter',
          correctAnswer: 'Jupiter',
          seconds: 4,
        ),
        const _ReviewCard(
          question: '2. Which city is the capital of Egypt?',
          answer: 'Alexandria',
          correctAnswer: 'Cairo',
          seconds: 9,
        ),
        const _ReviewCard(
          question: '3. How many sides does a hexagon have?',
          answer: 'Six',
          correctAnswer: 'Six',
          seconds: 8,
        ),
        const _ReviewCard(
          question: '4. Which ocean lies between Africa and Australia?',
          correctAnswer: 'Indian Ocean',
          seconds: 20,
        ),
        const _ReviewCard(
          question: '5. What gas do plants take in during photosynthesis?',
          answer: 'Carbon dioxide',
          correctAnswer: 'Carbon dioxide',
          seconds: 17,
        ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.question,
    this.answer,
    required this.correctAnswer,
    required this.seconds,
  });

  final String question;
  final String? answer;
  final String correctAnswer;
  final int seconds;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (status, icon, background, foreground) = switch (answer) {
      null => (
        'Time ran out',
        Icons.schedule,
        colors.surfaceContainerHighest,
        colors.onSurface,
      ),
      _ when answer == correctAnswer => (
        'Correct',
        Icons.check_circle_outline,
        colors.secondaryContainer,
        colors.onSecondaryContainer,
      ),
      _ => (
        'Incorrect',
        Icons.cancel_outlined,
        colors.errorContainer,
        colors.onErrorContainer,
      ),
    };

    return Card(
      margin: EdgeInsets.zero,
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 4,
              children: [
                Chip(
                  backgroundColor: background,
                  side: BorderSide.none,
                  avatar: Icon(icon, size: 16, color: foreground),
                  label: Text(status),
                  labelStyle: theme.textTheme.labelMedium?.copyWith(
                    color: foreground,
                  ),
                ),
                Text('${seconds}s taken', style: theme.textTheme.labelMedium),
              ],
            ),
            Text(question, style: theme.textTheme.titleMedium),
            Text('Your answer: ${answer ?? 'No answer'}'),
            Text('Correct answer: $correctAnswer'),
          ],
        ),
      ),
    );
  }
}
