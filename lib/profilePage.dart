import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_spacing.dart';
import 'accuracy_card.dart';
import 'challenges_screen.dart';
import 'daily_progress.dart';
import 'leaderboard_card.dart';
import 'leaderboard_view_model.dart';
import 'match_history_screen.dart';
import 'nickname_dialog.dart';
import 'profile_view_model.dart';
import 'score_sync_controller.dart';
import 'settings_screen.dart';

class profilePage extends StatefulWidget {
  const profilePage({super.key});

  @override
  State<profilePage> createState() => _profilePageState();
}

class _profilePageState extends State<profilePage> {
  late final _daily = DailyProgressStore().load(
    context.read<ProfileViewModel>().player!.uid,
  );

  late final LeaderboardViewModel _board;
  late var _accuracy = context.read<ProfileViewModel>().loadAccuracy();

  void _reloadAccuracy() {
    final profile = context.read<ProfileViewModel>();
    if (profile.player == null) return;
    setState(() {
      _accuracy = profile.loadAccuracy();
    });
  }

  @override
  void initState() {
    super.initState();
    _board = LeaderboardViewModel(context.read<ScoreSyncController>());
  }

  @override
  void dispose() {
    _board.dispose();
    super.dispose();
  }

  static const _weekDays = ["M", "T", "W", "T", "F", "S", "S"];

  @override
  Widget build(BuildContext context) {
    final player = context.watch<ProfileViewModel>().player;
    if (player == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile Info"),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: context.gaps.padding,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Profile Header Card
                  _buildProfileHeader(
                    theme,
                    colorScheme,
                    name: player.isGuest
                        ? 'Guest'
                        : player.displayName ?? 'Player',
                    email: player.email,
                    canEdit: !player.isGuest,
                  ),
                  SizedBox(height: context.gaps.large),

                  // Stats Summary (World Ranking, Points, Streak)
                  FutureBuilder(
                    future: _daily,
                    builder: (context, snapshot) => ListenableBuilder(
                      listenable: _board,
                      builder: (context, _) => _buildStatsRow(
                        theme,
                        colorScheme,
                        snapshot.data?.streak(DateTime.now()),
                      ),
                    ),
                  ),
                  SizedBox(height: context.gaps.large),

                  Card(
                    color: colorScheme.surfaceContainerLow,
                    child: ListTile(
                      leading: const Icon(Icons.history),
                      title: const Text('Match history'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                MatchHistoryScreen(ownerUid: player.uid),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: context.gaps.large),

                  if (!player.isGuest)
                    Card(
                      color: colorScheme.surfaceContainerLow,
                      child: ListTile(
                        leading: const Icon(Icons.flag_outlined),
                        title: const Text('Friend challenges'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ChallengesScreen(uid: player.uid),
                            ),
                          );
                          if (mounted) _reloadAccuracy();
                        },
                      ),
                    ),
                  FutureBuilder(
                    future: _daily,
                    builder: (context, snapshot) => _buildStreakCard(
                      theme,
                      colorScheme,
                      snapshot.data ?? const DailyProgress(null, 0),
                    ),
                  ),
                  SizedBox(height: context.gaps.large),

                  AccuracyCard(stats: _accuracy, onRetry: _reloadAccuracy),
                  SizedBox(height: context.gaps.large),

                  LeaderboardCard(board: _board, nickname: player.displayName),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(
    ThemeData theme,
    ColorScheme colorScheme, {
    required String name,
    required String? email,
    required bool canEdit,
  }) {
    return Card(
      elevation: 2,
      color: colorScheme.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: context.gaps.padding,
        child: Row(
          children: [
            CircleAvatar(
              radius: MediaQuery.sizeOf(context).width < 360 ? 24 : 36,
              backgroundColor: colorScheme.primary,
              child: Icon(Icons.person, size: 40, color: colorScheme.onPrimary),
            ),
            SizedBox(width: context.gaps.large),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                  if (email != null) ...[
                    SizedBox(height: context.gaps.tiny),
                    Text(
                      email,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onPrimaryContainer.withValues(
                          alpha: 0.8,
                        ),
                      ),
                    ),
                  ],
                  if (canEdit)
                    TextButton.icon(
                      onPressed: () => showNicknameDialog(context),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Edit nickname'),
                      style: TextButton.styleFrom(
                        foregroundColor: colorScheme.onPrimaryContainer,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsRow(ThemeData theme, ColorScheme colorScheme, int? streak) {
    final rank = _board.worldRank?.rank;
    final total = _board.total;
    final format = MaterialLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            theme,
            colorScheme,
            icon: Icons.emoji_events,
            iconColor: colorScheme.primary,
            label: "World Rank",
            value: rank == null ? '—' : '#${format.formatDecimal(rank)}',
          ),
        ),
        SizedBox(width: context.gaps.medium),
        Expanded(
          child: _buildStatCard(
            theme,
            colorScheme,
            icon: Icons.stars,
            iconColor: colorScheme.secondary,
            label: "Total Score",
            value: total == null ? '—' : format.formatDecimal(total),
          ),
        ),
        SizedBox(width: context.gaps.medium),
        Expanded(
          child: _buildStatCard(
            theme,
            colorScheme,
            icon: Icons.whatshot,
            iconColor: colorScheme.tertiary,
            label: "Daily streak",
            value: streak == null
                ? '—'
                : '$streak ${streak == 1 ? 'day' : 'days'}',
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    ThemeData theme,
    ColorScheme colorScheme, {
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: context.gaps.large,
          horizontal: context.gaps.tiny,
        ),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 28),
            SizedBox(height: context.gaps.small),
            Text(
              value,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            SizedBox(height: context.gaps.tiny),
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStreakCard(
    ThemeData theme,
    ColorScheme colorScheme,
    DailyProgress progress,
  ) {
    final today = DateTime.now();
    final last = DateTime.tryParse(progress.lastDay ?? '');
    final start = last == null
        ? null
        : DailyProgress.dateKey(
            DateTime(last.year, last.month, last.day - progress.days + 1),
          );
    final active = List.generate(7, (i) {
      final date = DailyProgress.dateKey(
        DateTime(today.year, today.month, today.day - today.weekday + 1 + i),
      );
      return start != null &&
          date.compareTo(start) >= 0 &&
          date.compareTo(progress.lastDay!) <= 0;
    });
    final count = active.where((day) => day).length;
    return Card(
      child: Padding(
        padding: context.gaps.padding,
        child: Column(
          spacing: context.gaps.large,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: context.gaps.small,
              runSpacing: context.gaps.tiny,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.whatshot, color: colorScheme.tertiary),
                    SizedBox(width: context.gaps.small),
                    Flexible(
                      child: Text(
                        'Quiz Streak',
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                Text(
                  '$count/7 days in current streak',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colorScheme.tertiary,
                  ),
                ),
              ],
            ),
            Row(
              spacing: context.gaps.tiny,
              children: [
                for (var i = 0; i < _weekDays.length; i++)
                  Expanded(
                    child: Column(
                      spacing: context.gaps.small,
                      children: [
                        Text(_weekDays[i], style: theme.textTheme.labelLarge),
                        Container(
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: active[i]
                                ? colorScheme.primaryContainer
                                : colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            active[i] ? Icons.check : Icons.remove,
                            color: active[i]
                                ? colorScheme.onPrimaryContainer
                                : colorScheme.onSurfaceVariant,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
