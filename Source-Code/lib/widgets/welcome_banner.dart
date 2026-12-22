import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';

const List<String> _weekdays = [
  'MONDAY',
  'TUESDAY',
  'WEDNESDAY',
  'THURSDAY',
  'FRIDAY',
  'SATURDAY',
  'SUNDAY',
];

const List<String> _months = [
  'JANUARY',
  'FEBRUARY',
  'MARCH',
  'APRIL',
  'MAY',
  'JUNE',
  'JULY',
  'AUGUST',
  'SEPTEMBER',
  'OCTOBER',
  'NOVEMBER',
  'DECEMBER',
];

/// Warm, date-aware welcome header for the dashboard.
class WelcomeBanner extends StatelessWidget {
  const WelcomeBanner({
    super.key,
    required this.profileTaken,
    required this.logCount,
    required this.challengeCount,
    required this.featuredCount,
    required this.onQuiz,
    required this.onToggleTheme,
    required this.isDark,
    required this.onBrowse,
  });

  final bool profileTaken;
  final int logCount;
  final int challengeCount;
  final int featuredCount;
  final VoidCallback onQuiz;
  final VoidCallback onToggleTheme;
  final bool isDark;
  final VoidCallback onBrowse;

  static String greetingAt(DateTime now) {
    if (now.hour < 12) return 'Good morning';
    if (now.hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  static String dateLabel(DateTime now) =>
      '${_weekdays[now.weekday - 1]}, ${now.day} ${_months[now.month - 1]}';

  static String subtitleFor({
    required bool profileTaken,
    required int logCount,
    required int challengeCount,
  }) {
    if (logCount > 0) {
      return 'You have $logCount check-in${logCount == 1 ? '' : 's'} logged. '
          'Notice what lifts you and pick one small thing for today.';
    }
    if (challengeCount > 0) {
      return 'Your 7-day start is underway. A few gentle minutes is more than enough.';
    }
    if (profileTaken) {
      return 'Your shortlist is ready — a cheap, beginner-friendly hobby is waiting.';
    }
    return 'A 2-minute quiz finds hobbies that fit your energy, time and budget.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final now = DateTime.now();

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 18, 18),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(22),
        border: AppTheme.outlineOf(context, 2),
        boxShadow: AppTheme.cardShadowOf(context),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -28,
            top: 40,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppTheme.coral.withValues(alpha: 0.35),
                shape: BoxShape.circle,
                border: AppTheme.outlineOf(context),
              ),
            ),
          ),
          Positioned(
            right: 74,
            bottom: -36,
            child: Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
                border: AppTheme.outlineOf(context),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: scheme.onPrimaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      dateLabel(now),
                      style: AppTheme.eyebrowOf(context, color: scheme.primaryContainer)
                          .copyWith(fontSize: 9, letterSpacing: 1),
                    ),
                  ),
                  const Spacer(),
                  Text('🧭', style: const TextStyle(fontSize: 26)),
                  const SizedBox(width: 6),
                  IconButton(
                    tooltip: 'Toggle light / dark theme',
                    onPressed: onToggleTheme,
                    icon: Icon(
                      isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    'HobbyHunt',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.8,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(color: AppTheme.coral, shape: BoxShape.circle),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${greetingAt(now)}, curious mind',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: Text(
                  subtitleFor(
                    profileTaken: profileTaken,
                    logCount: logCount,
                    challengeCount: challengeCount,
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: onQuiz,
                    icon: const Icon(Icons.bolt_outlined),
                    label: Text(profileTaken ? 'Retake the quiz' : 'Take the interest quiz'),
                  ),
                  OutlinedButton.icon(
                    onPressed: onBrowse,
                    icon: const Icon(Icons.grid_view_rounded, size: 18),
                    label: const Text('Browse hobbies'),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(12),
                  border: AppTheme.outlineOf(context),
                ),
                child: Row(
                  children: [
                    _Stat(value: '$featuredCount', label: 'HOBBIES'),
                    _Divider(),
                    _Stat(value: '$challengeCount', label: 'ACTIVE'),
                    _Divider(),
                    _Stat(value: '$logCount', label: 'CHECK-INS'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        width: 1.5,
        height: 28,
        color: Theme.of(context).colorScheme.outlineVariant,
      );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: -0.6,
              color: theme.colorScheme.onSurface,
            ),
          ),
          Text(label, style: AppTheme.eyebrowOf(context).copyWith(fontSize: 9, letterSpacing: 1)),
        ],
      ),
    );
  }
}
