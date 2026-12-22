import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';

import '../../app/navigation.dart';
import '../../app/theme.dart';
import '../../data/hobby_catalog.dart';
import '../../models/challenge_state.dart';
import '../../models/hobby.dart';
import '../../models/quiz_profile.dart';
import '../../screens/discover/hobby_detail_screen.dart';
import '../../screens/onboarding/quiz_screen.dart';
import '../../screens/onboarding/results_screen.dart';
import '../../services/fit_score_service.dart';
import '../../services/recommendation_service.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/section_header.dart';

/// Insights tab: hobby progress, finished challenges, mood statistics,
/// activity charts, adaptive suggestions and local data controls.
class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  Future<void> _openQuiz(BuildContext context, HobbyHuntScope scope) async {
    final result = await Navigator.of(context).push<QuizProfile>(
      MaterialPageRoute(builder: (_) => const QuizScreen()),
    );
    if (result != null && context.mounted) {
      await scope.onCompleteQuiz(result);
      if (!context.mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ResultsScreen(profile: result)),
      );
    }
  }

  void _openHobby(BuildContext context, Hobby hobby) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => HobbyDetailScreen(hobby: hobby)),
    );
  }

  Future<void> _exportData(BuildContext context, HobbyHuntScope scope) async {
    final json = scope.onExportJson();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Export your data'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Everything HobbyHunt stores on this device, as JSON. Nothing is uploaded.',
                style: Theme.of(dialogContext).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Container(
                constraints: const BoxConstraints(maxHeight: 220),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(dialogContext).colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                  border: AppTheme.outlineOf(dialogContext),
                ),
                child: SelectableText(
                  json,
                  style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: json));
              if (!dialogContext.mounted) return;
              Navigator.of(dialogContext).pop();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Copied your data to the clipboard')),
                );
              }
            },
            icon: const Icon(Icons.copy, size: 18),
            label: const Text('Copy JSON'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context, HobbyHuntScope scope) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear all data?'),
        content: const Text(
          'This removes your quiz profile, challenges and mood check-ins from this device. It cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep my data'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear everything'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await scope.onClearAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = HobbyHuntScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    const fitService = FitScoreService();
    final fits = fitService.summarize(logs: scope.logs, challenges: scope.challenges);
    final stats = MoodStats.fromLogs(scope.logs);
    final activity = fitService.last7Days(scope.logs, scope.challenges);
    final peakActivity = activity.fold<int>(0, (best, day) => day.total > best ? day.total : best);
    final entries = scope.challenges
        .map((state) => (state: state, hobby: findHobbyById(state.hobbyId)))
        .where((entry) => entry.hobby != null)
        .toList();
    final inProgress = entries.where((e) => !e.state.isFinished).toList();
    final completed = entries.where((e) => e.state.isFinished).toList();
    final totalDays = scope.challenges.fold<int>(
      0,
      (sum, c) => sum + c.completedDays.length,
    );
    final suggestions = scope.profile == null
        ? <HobbyMatch>[]
        : recommend(scope.profile!, logs: scope.logs, challenges: scope.challenges)
            .take(3)
            .toList();
    final chartedFits = fits.values.where((f) => f.hasData).toList()
      ..sort((a, b) => b.fitScore.compareTo(a.fitScore));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
      children: [
        Text(
          'Insights',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w900,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 4),
        Text('YOUR PROGRESS · MOOD PATTERNS · STORED ON THIS DEVICE', style: AppTheme.eyebrowOf(context)),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 700 ? 4 : 2;
            final gap = 10.0;
            final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
            final cards = [
              _StatCard(
                width: width,
                label: 'ACTIVE PLANS',
                value: '${inProgress.length}',
                emoji: '🗓️',
                color: scheme.primaryContainer,
              ),
              _StatCard(
                width: width,
                label: 'COMPLETED',
                value: '${completed.length}',
                emoji: '🏅',
                color: scheme.secondaryContainer,
              ),
              _StatCard(
                width: width,
                label: 'DAYS DONE',
                value: '$totalDays',
                emoji: '✅',
                color: scheme.tertiaryContainer,
              ),
              _StatCard(
                width: width,
                label: 'CHECK-INS',
                value: '${stats.sessions}',
                emoji: '📔',
                color: scheme.surfaceContainerLowest,
              ),
            ];
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: cards,
            );
          },
        ),
        const SizedBox(height: 28),
        const SectionHeader(title: 'Hobby progress', subtitle: '7-DAY PLANS · TAP TO OPEN'),
        const SizedBox(height: 12),
        if (inProgress.isEmpty)
          EmptyState(
            emoji: completed.isNotEmpty ? '🎉' : '🧭',
            title: completed.isNotEmpty ? 'Every plan is finished!' : 'No hobby progress yet',
            subtitle: completed.isNotEmpty
                ? 'Lovely work. Pick another gentle start from the Challenges tab.'
                : 'Start a 7-day challenge from the Challenges tab and watch your days add up here.',
          )
        else
          for (final entry in inProgress) ...[
            _ProgressCard(
              hobby: entry.hobby!,
              state: entry.state,
              fit: fits[entry.hobby!.id],
              onOpen: () => _openHobby(context, entry.hobby!),
            ),
            const SizedBox(height: 12),
          ],
        const SizedBox(height: 22),
        const SectionHeader(title: 'Completed challenges', subtitle: 'ALL 7 DAYS CHECKED OFF'),
        const SizedBox(height: 12),
        if (completed.isEmpty)
          const EmptyState(
            emoji: '🏅',
            title: 'No finished challenges yet',
            subtitle: 'Check off all 7 days of any plan to earn a finished stamp here.',
          )
        else
          for (final entry in completed) ...[
            _CompletedCard(
              hobby: entry.hobby!,
              state: entry.state,
              fit: fits[entry.hobby!.id],
              onOpen: () => _openHobby(context, entry.hobby!),
            ),
            const SizedBox(height: 12),
          ],
        const SizedBox(height: 22),
        const SectionHeader(title: 'Mood statistics', subtitle: 'AVERAGES ACROSS YOUR CHECK-INS'),
        const SizedBox(height: 12),
        if (stats.sessions == 0)
          const EmptyState(
            emoji: '📊',
            title: 'No mood statistics yet',
            subtitle: 'Log a before/after check-in and your averages will appear here.',
          )
        else ...[
          _MoodSummary(stats: stats),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Before → after a session',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 14),
                  _MoodBar(
                    label: 'BEFORE',
                    value: stats.avgBefore,
                    color: scheme.outlineVariant,
                  ),
                  const SizedBox(height: 12),
                  _MoodBar(
                    label: 'AFTER',
                    value: stats.avgAfter,
                    color: AppTheme.coral,
                  ),
                  if (stats.topTags.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text('FEELING TAGS', style: AppTheme.eyebrowOf(context).copyWith(fontSize: 10)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final tag in stats.topTags)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: scheme.primaryContainer,
                              borderRadius: BorderRadius.circular(9),
                              border: AppTheme.outlineOf(context, 1),
                            ),
                            child: Text(
                              '${tag.key} ×${tag.value}',
                              style: AppTheme.eyebrowOf(context, color: scheme.onPrimaryContainer)
                                  .copyWith(fontSize: 10, letterSpacing: 0.4),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 22),
        const SectionHeader(title: 'Activity charts', subtitle: 'LAST 7 DAYS · CHECK-INS + CHALLENGE DAYS'),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'This week',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const Spacer(),
                    _ChartLegend(
                      checkInColor: scheme.primary,
                      challengeColor: AppTheme.coral,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _WeeklyBarChart(days: activity, peak: peakActivity),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'How each hobby feels',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  'FIT SCORE FROM MOOD LIFT, ENJOYMENT AND COMPLETED DAYS',
                  style: AppTheme.eyebrowOf(context).copyWith(fontSize: 9),
                ),
                const SizedBox(height: 14),
                if (chartedFits.isEmpty)
                  Text(
                    'Try a hobby or log a check-in to build your first chart.',
                    style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  )
                else
                  for (final fit in chartedFits.take(6)) ...[
                    _HobbyFitBar(fit: fit, hobby: findHobbyById(fit.hobbyId)),
                    const SizedBox(height: 10),
                  ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        SectionHeader(
          title: 'What suits you',
          subtitle: 'ADAPTIVE PICKS FROM YOUR QUIZ & CHECK-INS',
          action: scope.profile == null
              ? OutlinedButton(
                  onPressed: () => _openQuiz(context, scope),
                  child: const Text('Take quiz'),
                )
              : null,
        ),
        const SizedBox(height: 12),
        if (suggestions.isEmpty)
          const EmptyState(
            emoji: '🧭',
            title: 'Take the 2-minute quiz',
            subtitle: 'Your answers help us shortlist cheap, beginner-friendly hobbies.',
          )
        else
          for (final match in suggestions) ...[
            _SuggestionTile(
              match: match,
              onOpen: () => _openHobby(context, match.hobby),
            ),
            const SizedBox(height: 10),
          ],
        const SizedBox(height: 22),
        const SectionHeader(title: 'Your data', subtitle: 'OFFLINE-FIRST · NO ACCOUNT, NO UPLOADS'),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Everything stays on this device',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 6),
                Text(
                  'Export a JSON copy or clear your quiz, challenges and check-ins at any time.',
                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _exportData(context, scope),
                      icon: const Icon(Icons.download_outlined, size: 18),
                      label: const Text('Export JSON'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _confirmClear(context, scope),
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: const Text('Clear all data'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.width,
    required this.label,
    required this.value,
    required this.emoji,
    required this.color,
  });

  final double width;
  final String label;
  final String value;
  final String emoji;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: width,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        border: AppTheme.outlineOf(context),
        boxShadow: AppTheme.cardShadowOf(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 16)),
              const Spacer(),
              Text(label, style: AppTheme.eyebrowOf(context).copyWith(fontSize: 8)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: -0.8,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.hobby,
    required this.state,
    required this.fit,
    required this.onOpen,
  });

  final Hobby hobby;
  final ChallengeState state;
  final HobbyFit? fit;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = Color(hobby.accentHex);
    final completed = state.completedDays.length;
    final percent = (state.progress * 100).round();
    final nextTask = hobby.challengeDays[state.nextDay - 1];
    final fitValue = fit;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 6, color: accent),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: AppTheme.outlineOf(context),
                      ),
                      alignment: Alignment.center,
                      child: Text(hobby.emoji, style: const TextStyle(fontSize: 25)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hobby.name,
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                          ),
                          Text(
                            '$completed OF 7 DAYS DONE',
                            style: AppTheme.eyebrowOf(context).copyWith(fontSize: 9),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppTheme.coral,
                        borderRadius: BorderRadius.circular(8),
                        border: AppTheme.outlineOf(context, 1),
                      ),
                      child: Text(
                        '$percent%',
                        style: const TextStyle(
                          color: AppTheme.ink,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    for (var day = 1; day <= 7; day++) ...[
                      Expanded(
                        child: Semantics(
                          label: 'Day $day ${state.completedDays.contains(day) ? 'done' : 'not done'}',
                          child: Container(
                            height: 26,
                            margin: EdgeInsets.only(right: day == 7 ? 0 : 5),
                            decoration: BoxDecoration(
                              color: state.completedDays.contains(day) ? scheme.primary : scheme.surfaceContainer,
                              borderRadius: BorderRadius.circular(7),
                              border: AppTheme.outlineOf(context, 1),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              state.completedDays.contains(day) ? '✓' : '$day',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                color: state.completedDays.contains(day)
                                    ? scheme.onPrimary
                                    : scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: state.progress,
                    minHeight: 8,
                    backgroundColor: scheme.surfaceContainer,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'NEXT · DAY ${state.nextDay.toString().padLeft(2, '0')}: $nextTask',
                  style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                if (fitValue != null && fitValue.sessions > 0) ...[
                  const SizedBox(height: 6),
                  Text(
                    '${fitValue.sessions} check-in${fitValue.sessions == 1 ? '' : 's'} · avg mood lift '
                    '${fitValue.avgMoodLift >= 0 ? '+' : ''}${fitValue.avgMoodLift.toStringAsFixed(1)}',
                    style: AppTheme.eyebrowOf(context).copyWith(fontSize: 9),
                  ),
                ],
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
                    onPressed: onOpen,
                    icon: const Icon(Icons.arrow_forward, size: 16),
                    label: const Text('Open plan'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CompletedCard extends StatelessWidget {
  const _CompletedCard({
    required this.hobby,
    required this.state,
    required this.fit,
    required this.onOpen,
  });

  final Hobby hobby;
  final ChallengeState state;
  final HobbyFit? fit;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = Color(hobby.accentHex);
    final fitValue = fit;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(13),
                  border: AppTheme.outlineOf(context),
                ),
                alignment: Alignment.center,
                child: Text(hobby.emoji, style: const TextStyle(fontSize: 26)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hobby.name,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '7/7 DAYS · STARTED '
                      '${state.startedAt.day}/${state.startedAt.month}/${state.startedAt.year}',
                      style: AppTheme.eyebrowOf(context).copyWith(fontSize: 9),
                    ),
                    if (fitValue != null && fitValue.sessions > 0) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${fitValue.sessions} check-ins · ${fitValue.fitScore}% fit',
                        style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.coral,
                  borderRadius: BorderRadius.circular(8),
                  border: AppTheme.outlineOf(context, 1),
                ),
                child: Text(
                  'DONE',
                  style: AppTheme.eyebrowOf(context, color: AppTheme.ink)
                      .copyWith(fontSize: 10, letterSpacing: 0.8),
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward_ios, size: 15, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoodSummary extends StatelessWidget {
  const _MoodSummary({required this.stats});

  final MoodStats stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final items = [
      ('AVG LIFT', '${stats.avgLift >= 0 ? '+' : ''}${stats.avgLift.toStringAsFixed(1)}', scheme.primaryContainer),
      ('ENJOYMENT', '${stats.avgEnjoyment.toStringAsFixed(1)}/5', scheme.secondaryContainer),
      ('ENERGY', '${stats.avgEnergy.toStringAsFixed(1)}/5', scheme.tertiaryContainer),
    ];
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: items[i].$3,
                borderRadius: BorderRadius.circular(14),
                border: AppTheme.outlineOf(context),
                boxShadow: AppTheme.cardShadowOf(context),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(items[i].$1, style: AppTheme.eyebrowOf(context).copyWith(fontSize: 8)),
                  const SizedBox(height: 6),
                  Text(
                    items[i].$2,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.6,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (i != items.length - 1) const SizedBox(width: 10),
        ],
      ],
    );
  }
}

class _MoodBar extends StatelessWidget {
  const _MoodBar({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: AppTheme.eyebrowOf(context).copyWith(fontSize: 10)),
            const Spacer(),
            Text(
              '${value.toStringAsFixed(1)} / 5',
              style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w900),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(7),
          child: LinearProgressIndicator(
            value: (value / 5).clamp(0.0, 1.0),
            minHeight: 12,
            backgroundColor: theme.colorScheme.surfaceContainer,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _ChartLegend extends StatelessWidget {
  const _ChartLegend({required this.checkInColor, required this.challengeColor});

  final Color checkInColor;
  final Color challengeColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 9, height: 9, color: checkInColor),
        const SizedBox(width: 4),
        Text('LOG', style: AppTheme.eyebrowOf(context).copyWith(fontSize: 8)),
        const SizedBox(width: 10),
        Container(width: 9, height: 9, color: challengeColor),
        const SizedBox(width: 4),
        Text('DAYS', style: AppTheme.eyebrowOf(context).copyWith(fontSize: 8)),
      ],
    );
  }
}

class _WeeklyBarChart extends StatelessWidget {
  const _WeeklyBarChart({required this.days, required this.peak});

  final List<DailyActivity> days;
  final int peak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final scale = peak == 0 ? 1.0 : 96.0 / peak;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < days.length; i++) ...[
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  days[i].total == 0 ? '' : '${days[i].total}',
                  style: AppTheme.eyebrowOf(context).copyWith(fontSize: 9),
                ),
                const SizedBox(height: 4),
                Container(
                  width: double.infinity,
                  height: 110,
                  padding: const EdgeInsets.fromLTRB(6, 0, 6, 0),
                  alignment: Alignment.bottomCenter,
                  decoration: BoxDecoration(
                    color: days[i].isToday
                        ? scheme.primaryContainer.withValues(alpha: 0.45)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (days[i].completedDays > 0)
                        Container(
                          width: double.infinity,
                          height: (days[i].completedDays * scale).clamp(4.0, 96.0).toDouble(),
                          decoration: BoxDecoration(
                            color: AppTheme.coral,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
                            border: AppTheme.outlineOf(context, 1),
                          ),
                        ),
                      if (days[i].checkIns > 0)
                        Container(
                          width: double.infinity,
                          height: (days[i].checkIns * scale).clamp(4.0, 96.0).toDouble(),
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            borderRadius: days[i].completedDays == 0
                                ? const BorderRadius.vertical(top: Radius.circular(5))
                                : BorderRadius.zero,
                            border: AppTheme.outlineOf(context, 1),
                          ),
                        ),
                      if (days[i].total == 0)
                        Container(
                          width: double.infinity,
                          height: 4,
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainer,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  days[i].label,
                  style: AppTheme.eyebrowOf(context).copyWith(
                    fontSize: 9,
                    color: days[i].isToday ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                ),
                if (days[i].isToday)
                  Text('TODAY', style: AppTheme.eyebrowOf(context).copyWith(fontSize: 7)),
              ],
            ),
          ),
          if (i != days.length - 1) const SizedBox(width: 5),
        ],
      ],
    );
  }
}

class _HobbyFitBar extends StatelessWidget {
  const _HobbyFitBar({required this.fit, required this.hobby});

  final HobbyFit fit;
  final Hobby? hobby;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = hobby == null ? AppTheme.marigold : Color(hobby!.accentHex);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(hobby?.emoji ?? '🌿', style: const TextStyle(fontSize: 17)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                hobby?.name ?? fit.hobbyId,
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              '${fit.fitScore}%',
              style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w900),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: (fit.fitScore / 100).clamp(0.0, 1.0),
            minHeight: 9,
            backgroundColor: scheme.surfaceContainer,
            color: accent,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          '${fit.completedDays}/7 DAYS · ${fit.sessions} CHECK-INS · '
          'AVG LIFT ${fit.avgMoodLift >= 0 ? '+' : ''}${fit.avgMoodLift.toStringAsFixed(1)}',
          style: AppTheme.eyebrowOf(context).copyWith(fontSize: 8),
        ),
      ],
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile({required this.match, required this.onOpen});

  final HobbyMatch match;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = Color(match.hobby.accentHex);
    return Card(
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: AppTheme.outlineOf(context),
                ),
                alignment: Alignment.center,
                child: Text(match.hobby.emoji, style: const TextStyle(fontSize: 24)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      match.hobby.name,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      match.reasons.first,
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                  border: AppTheme.outlineOf(context, 1),
                ),
                child: Text(
                  '${match.matchPercent}%',
                  style: AppTheme.eyebrowOf(context, color: scheme.onPrimaryContainer)
                      .copyWith(fontSize: 10, letterSpacing: 0),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
