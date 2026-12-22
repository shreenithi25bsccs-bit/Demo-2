import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../models/challenge_state.dart';
import '../models/hobby.dart';
import 'section_header.dart';

class ChallengePlanView extends StatelessWidget {
  const ChallengePlanView({
    super.key,
    required this.hobby,
    this.state,
    this.onToggleDay,
  });

  final Hobby hobby;
  final ChallengeState? state;
  final void Function(int day)? onToggleDay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final active = state != null;
    final done = state?.completedDays ?? const <int>{};
    final nextDay = state?.nextDay ?? 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: '7-day beginner challenge',
          subtitle: active
              ? '${done.length} OF 7 DAYS DONE · ${hobby.minutesPerDay} MIN EACH'
              : '${hobby.minutesPerDay} MIN A DAY · NO EXPERIENCE NEEDED',
        ),
        const SizedBox(height: 12),
        if (active) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
              border: AppTheme.outlineOf(context),
            ),
            child: Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: state!.progress,
                      minHeight: 10,
                      backgroundColor: scheme.surfaceContainerLowest,
                      color: scheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${(state!.progress * 100).round()}%',
                  style: TextStyle(fontWeight: FontWeight.w900, color: scheme.onPrimaryContainer),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        Card(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                for (var i = 0; i < hobby.challengeDays.length; i++) ...[
                  _DayRow(
                    day: i + 1,
                    text: hobby.challengeDays[i],
                    completed: done.contains(i + 1),
                    isNext: active && !state!.isFinished && nextDay == i + 1,
                    onTap: active && onToggleDay != null ? () => onToggleDay!(i + 1) : null,
                  ),
                  if (i < hobby.challengeDays.length - 1)
                    Divider(height: 1, color: scheme.outlineVariant),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.day,
    required this.text,
    required this.completed,
    required this.isNext,
    required this.onTap,
  });

  final int day;
  final String text;
  final bool completed;
  final bool isNext;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: completed
              ? scheme.primaryContainer
              : isNext
                  ? AppTheme.coral
                  : scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(9),
          border: AppTheme.outlineOf(context),
        ),
        alignment: Alignment.center,
        child: completed
            ? Icon(Icons.check, size: 20, color: scheme.onPrimaryContainer)
            : Text(
                day.toString().padLeft(2, '0'),
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                  color: isNext ? AppTheme.ink : scheme.onSurface,
                ),
              ),
      ),
      title: Text(
        text,
        style: TextStyle(
          fontWeight: isNext ? FontWeight.w800 : FontWeight.w600,
          color: completed ? scheme.onSurfaceVariant : scheme.onSurface,
          decoration: completed ? TextDecoration.lineThrough : null,
        ),
      ),
      subtitle: isNext
          ? Text('NEXT UP', style: AppTheme.eyebrowOf(context, color: AppTheme.ink).copyWith(fontSize: 10))
          : null,
      trailing: onTap != null
          ? Icon(
              completed ? Icons.check_circle : Icons.radio_button_unchecked,
              color: completed ? scheme.primary : scheme.outlineVariant,
            )
          : null,
    );
  }
}
