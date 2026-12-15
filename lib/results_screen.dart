import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_spacing.dart';
import 'daily_progress.dart';
import 'match_history_store.dart';
import 'match_result.dart';
import 'player_store.dart';
import 'score_sync_controller.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({
    super.key,
    required this.result,
    this.owner,
    this.isPack = false,
    this.challengeId,
    this.dailyOwnerUid,
    this.dailyDate,
    this.onSaved,
  });

  final MatchResult result;
  final LocalPlayer? owner;
  final bool isPack;
  final String? challengeId;
  final String? dailyOwnerUid;
  final DateTime? dailyDate;
  final VoidCallback? onSaved;

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  Future<void>? _saveRequest;

  String get _roundTitle {
    if (widget.result.isSample) return 'Sample round';
    if (widget.result.players.length > 1) return 'Pass-and-play';
    if (widget.challengeId != null) return 'Friend challenge';
    if (widget.dailyDate != null) return 'Daily challenge';
    if (widget.isPack) return 'Custom question pack';
    return widget.owner == null ? 'Single player' : 'Solo round';
  }

  @override
  void initState() {
    super.initState();
    if (widget.owner != null) {
      _saveRequest = _saveResult();
    }
  }

  Future<void> _saveResult() async {
    final sync = context.read<ScoreSyncController?>();
    final owner = widget.owner!;
    final queued = await MatchHistoryStore.instance.save(
      widget.result,
      owner: owner,
      isPack: widget.isPack,
      challengeId: widget.challengeId,
    );
    if (queued && sync != null && sync.ownerUid == owner.uid) {
      unawaited(sync.sync());
    }
    final dailyUid = widget.dailyOwnerUid;
    final dailyDate = widget.dailyDate;
    if (dailyUid != null && dailyDate != null && !widget.result.isSample) {
      await DailyProgressStore().record(dailyUid, dailyDate);
    }
    widget.onSaved?.call();
  }

  @override
  Widget build(BuildContext context) {
    final saveRequest = _saveRequest;
    final score = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.gaps.small,
      children: [
        _ScoreCard(result: widget.result, title: _roundTitle),
        if (saveRequest != null)
          FutureBuilder<void>(
            future: saveRequest,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Text('Saving to match history…');
              }
              if (snapshot.hasError) {
                return Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: context.gaps.small,
                  children: [
                    const Text('Could not save this match.'),
                    TextButton(
                      onPressed: () => setState(() {
                        _saveRequest = _saveResult();
                      }),
                      child: const Text('Retry save'),
                    ),
                  ],
                );
              }
              return const Text('Saved to match history');
            },
          ),
      ],
    );
    final review = _AnswerReview(result: widget.result);

    return Scaffold(
      appBar: AppBar(title: const Text('Results & Review')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: context.gaps.padding,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth >= 680) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: context.gaps.large,
                      children: [
                        SizedBox(width: 260, child: score),
                        Expanded(child: review),
                      ],
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: context.gaps.large,
                    children: [score, review],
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
  const _ScoreCard({required this.result, required this.title});

  final MatchResult result;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final ink = colors.onPrimaryContainer;
    final correct = result.answers
        .where((answer) => answer.outcome == AnswerOutcome.correct)
        .length;
    final totalSeconds = result.answers.fold<int>(
      0,
      (total, answer) => total + answer.seconds,
    );
    final isSolo = result.players.length == 1;

    return Card(
      margin: EdgeInsets.zero,
      color: colors.primaryContainer,
      child: Padding(
        padding: context.gaps.padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: context.gaps.medium,
          children: [
            Row(
              spacing: context.gaps.medium,
              children: [
                CircleAvatar(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  child: const Icon(Icons.emoji_events_outlined),
                ),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(color: ink),
                  ),
                ),
              ],
            ),
            Text(
              '${result.category} · ${result.difficulty}',
              style: theme.textTheme.bodyMedium?.copyWith(color: ink),
            ),
            Text(
              isSolo ? 'Final score' : 'Player scores',
              style: theme.textTheme.labelLarge?.copyWith(color: ink),
            ),
            if (isSolo)
              Text(
                '${result.players.single.score} pts',
                style: theme.textTheme.displaySmall?.copyWith(color: ink),
              )
            else
              for (final player in result.players)
                Row(
                  spacing: context.gaps.small,
                  children: [
                    Expanded(
                      child: Text(
                        player.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: ink,
                        ),
                      ),
                    ),
                    Text(
                      '${player.score} pts',
                      style: theme.textTheme.titleMedium?.copyWith(color: ink),
                    ),
                  ],
                ),
            LinearProgressIndicator(
              value: result.answers.isEmpty
                  ? 0
                  : correct / result.answers.length,
              color: colors.primary,
              backgroundColor: colors.surface,
              borderRadius: const BorderRadius.all(Radius.circular(8)),
              semanticsLabel:
                  '$correct of ${result.answers.length} answers correct',
            ),
            Wrap(
              spacing: context.gaps.large,
              runSpacing: context.gaps.tiny,
              children: [
                Text(
                  '$correct of ${result.answers.length} correct',
                  style: theme.textTheme.bodyMedium?.copyWith(color: ink),
                ),
                Text(
                  '${totalSeconds}s total',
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
  const _AnswerReview({required this.result});

  final MatchResult result;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.gaps.medium,
      children: [
        Text('Answer review', style: Theme.of(context).textTheme.titleLarge),
        for (var index = 0; index < result.answers.length; index++)
          _ReviewCard(
            number: index + 1,
            answer: result.answers[index],
            playerName: result.players.length > 1
                ? result.players[result.answers[index].playerIndex].name
                : null,
          ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.number,
    required this.answer,
    this.playerName,
  });

  final int number;
  final MatchAnswer answer;
  final String? playerName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (icon, background, foreground) = switch (answer.outcome) {
      AnswerOutcome.correct => (
        Icons.check_circle_outline,
        colors.secondaryContainer,
        colors.onSecondaryContainer,
      ),
      AnswerOutcome.incorrect => (
        Icons.cancel_outlined,
        colors.errorContainer,
        colors.onErrorContainer,
      ),
      AnswerOutcome.skipped => (
        Icons.skip_next,
        colors.surfaceContainerHighest,
        colors.onSurface,
      ),
      AnswerOutcome.timedOut => (
        Icons.schedule,
        colors.surfaceContainerHighest,
        colors.onSurface,
      ),
    };

    return Card(
      margin: EdgeInsets.zero,
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: context.gaps.padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: context.gaps.small,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: context.gaps.medium,
              runSpacing: context.gaps.tiny,
              children: [
                Chip(
                  backgroundColor: background,
                  side: BorderSide.none,
                  avatar: Icon(icon, size: 16, color: foreground),
                  label: Text(answer.outcome.label),
                  labelStyle: theme.textTheme.labelMedium?.copyWith(
                    color: foreground,
                  ),
                ),
                Text(
                  '${answer.seconds}s taken',
                  style: theme.textTheme.labelMedium,
                ),
                if (playerName != null)
                  Text(playerName!, style: theme.textTheme.labelMedium),
              ],
            ),
            Text(
              '$number. ${answer.question}',
              style: theme.textTheme.titleMedium,
            ),
            Text('Answer given: ${answer.selectedAnswer ?? 'No answer'}'),
            Text('Correct answer: ${answer.correctAnswer}'),
          ],
        ),
      ),
    );
  }
}
