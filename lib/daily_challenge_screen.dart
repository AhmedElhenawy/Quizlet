import 'package:flutter/material.dart';

import 'app_spacing.dart';
import 'daily_progress.dart';
import 'game_settings.dart';
import 'question_screen.dart';
import 'trivia_api.dart';

class DailyChallengeScreen extends StatefulWidget {
  const DailyChallengeScreen({super.key, required this.uid});

  final String uid;

  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends State<DailyChallengeScreen> {
  final _store = DailyProgressStore();
  late var _progress = _store.load(widget.uid);

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final categories = TriviaApi.basicCategories.entries.toList();
    final day = DateTime.utc(now.year, now.month, now.day);
    final category =
        categories[(day.millisecondsSinceEpoch ~/ 86400000) %
            categories.length];
    return Scaffold(
      appBar: AppBar(title: const Text('Daily challenge')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: context.gaps.padding,
              children: [
                Text(
                  category.value,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                SizedBox(height: context.gaps.small),
                const Text('10 questions'),
                SizedBox(height: context.gaps.large),
                FutureBuilder<DailyProgress>(
                  future: _progress,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return TextButton(
                        onPressed: () {
                          setState(() {
                            _progress = _store.load(widget.uid);
                          });
                        },
                        child: const Text('Retry loading today’s challenge'),
                      );
                    }
                    final progress = snapshot.data;
                    if (progress == null) {
                      return const LinearProgressIndicator();
                    }
                    if (progress.playedToday(now)) {
                      return const Text('You finished today’s challenge.');
                    }
                    return FilledButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => QuestionScreen(
                            settings: GameSettings(
                              category: category.value,
                              categoryId: category.key,
                              difficulty: 'Any difficulty',
                              questionCount: 10,
                              playerNames: const [],
                            ),
                            dailyOwnerUid: widget.uid,
                            dailyDate: now,
                            onSaved: () {
                              if (mounted) {
                                setState(() {
                                  _progress = _store.load(widget.uid);
                                });
                              }
                            },
                          ),
                        ),
                      ),
                      child: const Text('Play today’s challenge'),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
