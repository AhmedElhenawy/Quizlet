import 'package:flutter/material.dart';

import 'app_spacing.dart';
import 'accuracy_stats.dart';

class AccuracyCard extends StatefulWidget {
  const AccuracyCard({super.key, required this.stats, required this.onRetry});

  final Future<AccuracyStats> stats;
  final VoidCallback onRetry;

  @override
  State<AccuracyCard> createState() => _AccuracyCardState();
}

class _AccuracyCardState extends State<AccuracyCard> {
  bool _recent = false;
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: context.gaps.padding,
        child: FutureBuilder<AccuracyStats>(
          future: widget.stats,
          builder: (context, snapshot) {
            final stats = snapshot.data;
            final overall = stats?.overall;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: context.gaps.medium,
              children: [
                Row(
                  spacing: context.gaps.medium,
                  children: [
                    Icon(Icons.insights, color: theme.colorScheme.primary),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Accuracy', style: theme.textTheme.titleMedium),
                          if (overall != null && overall.total > 0)
                            Text(
                              '${overall.correct} of ${overall.total} correct',
                              style: theme.textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                    if (overall != null && overall.total > 0)
                      SizedBox.square(
                        dimension: 64,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned.fill(
                              child: CircularProgressIndicator(
                                value: overall.fraction,
                                strokeWidth: 6,
                                backgroundColor:
                                    theme.colorScheme.surfaceContainerHighest,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.all(context.gaps.small),
                              child: FittedBox(
                                child: Text(
                                  overall.percentage,
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                if (snapshot.hasError) ...[
                  const Text('Could not load your accuracy.'),
                  TextButton(
                    onPressed: widget.onRetry,
                    child: const Text('Retry'),
                  ),
                ] else if (stats == null)
                  const LinearProgressIndicator()
                else if (stats.categories.isEmpty)
                  const Text('Finish a solo quiz to see your accuracy.')
                else ...[
                  SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: false, label: Text('By category')),
                      ButtonSegment(value: true, label: Text('Recent rounds')),
                    ],
                    selected: {_recent},
                    onSelectionChanged: (value) =>
                        setState(() => _recent = value.single),
                  ),
                  for (final entry
                      in _recent
                          ? stats.recent
                          : _showAll
                          ? stats.categories
                          : stats.categories.take(5))
                    _bar(context, entry),
                  if (!_recent && stats.categories.length > 5)
                    TextButton(
                      onPressed: () => setState(() => _showAll = !_showAll),
                      child: Text(
                        _showAll
                            ? 'Show fewer'
                            : 'All ${stats.categories.length} categories',
                      ),
                    ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _bar(BuildContext context, AccuracyEntry entry) {
    final theme = Theme.of(context);
    final format = MaterialLocalizations.of(context);
    final time = entry.playedAt;
    final title = entry.category == 'Any category'
        ? 'Mixed trivia'
        : entry.category;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: context.gaps.small,
      children: [
        Row(
          spacing: context.gaps.small,
          children: [
            Expanded(child: Text(title, style: theme.textTheme.bodyMedium)),
            Text(
              '${entry.correct}/${entry.total}  ·  ${entry.percentage}',
              style: theme.textTheme.labelLarge,
            ),
          ],
        ),
        LinearProgressIndicator(
          value: entry.fraction,
          minHeight: 8,
          borderRadius: BorderRadius.circular(8),
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
          semanticsLabel: title,
        ),
        if (time != null)
          Text(
            '${format.formatShortMonthDay(time)} · ${format.formatTimeOfDay(TimeOfDay.fromDateTime(time))}',
            style: theme.textTheme.bodySmall,
          ),
      ],
    );
  }
}
