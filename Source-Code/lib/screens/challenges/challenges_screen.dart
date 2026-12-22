import 'package:material_ui/material_ui.dart';

import '../../app/navigation.dart';
import '../../app/theme.dart';
import '../../data/hobby_catalog.dart';
import '../../models/challenge_state.dart';
import '../../models/hobby.dart';
import '../../services/recommendation_service.dart';
import '../../screens/discover/hobby_detail_screen.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/section_header.dart';

class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = HobbyHuntScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final active = scope.challenges
        .map((state) => (state: state, hobby: findHobbyById(state.hobbyId)))
        .where((entry) => entry.hobby != null)
        .toList();
    final suggestions = (scope.profile == null
            ? hobbyCatalog.take(3).toList()
            : recommend(scope.profile!, logs: scope.logs, challenges: scope.challenges)
                .take(3)
                .map((m) => m.hobby)
                .toList())
        .where((h) => !scope.challenges.any((c) => c.hobbyId == h.id))
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      children: [
        Text(
          '7-Day Challenges',
          style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -1),
        ),
        const SizedBox(height: 4),
        Text('SEVEN SMALL STEPS · NO PRESSURE', style: AppTheme.eyebrowOf(context)),
        const SizedBox(height: 22),
        const SectionHeader(title: 'In progress', subtitle: 'CHECK OFF A DAY WHEN YOU TRY IT'),
        const SizedBox(height: 12),
        if (active.isEmpty)
          const EmptyState(
            emoji: '🗓️',
            title: 'No challenge started yet',
            subtitle: 'Pick a gentle 7-day start below, or take the quiz for a tailored shortlist.',
          )
        else
          for (final entry in active) ...[
            _ActiveChallengeCard(
              hobby: entry.hobby!,
              state: entry.state,
              onOpen: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => HobbyDetailScreen(hobby: entry.hobby!)),
              ),
            ),
            const SizedBox(height: 12),
          ],
        if (suggestions.isNotEmpty) ...[
          const SizedBox(height: 16),
          const SectionHeader(title: 'Ready to try', subtitle: 'START WITH ONE SMALL DAY'),
          const SizedBox(height: 12),
          for (final hobby in suggestions) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(10),
                        border: AppTheme.outlineOf(context),
                      ),
                      alignment: Alignment.center,
                      child: Text(hobby.emoji, style: const TextStyle(fontSize: 24)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hobby.name,
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${hobby.minutesPerDay} MIN/DAY · ${hobby.costLevel.toUpperCase()}',
                            style: AppTheme.eyebrowOf(context).copyWith(fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                    FilledButton(
                      onPressed: () => scope.onStartChallenge(hobby.id),
                      child: const Text('Start'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ],
    );
  }
}

class _ActiveChallengeCard extends StatelessWidget {
  const _ActiveChallengeCard({
    required this.hobby,
    required this.state,
    required this.onOpen,
  });

  final Hobby hobby;
  final ChallengeState state;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final completed = state.completedDays.length;
    final progress = completed / 7.0;
    final nextStep = state.isFinished
        ? 'All 7 days done — nicely done!'
        : hobby.challengeDays[state.nextDay - 1];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(hobby.emoji, style: const TextStyle(fontSize: 28)),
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
                        style: AppTheme.eyebrowOf(context).copyWith(fontSize: 10),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.coral,
                    borderRadius: BorderRadius.circular(8),
                    border: AppTheme.outlineOf(context),
                  ),
                  child: Text(
                    '${(progress * 100).round()}%',
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: AppTheme.ink),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: scheme.surfaceContainer,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'DAY ${state.nextDay.toString().padLeft(2, '0')}: $nextStep',
              style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: onOpen,
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Open plan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
