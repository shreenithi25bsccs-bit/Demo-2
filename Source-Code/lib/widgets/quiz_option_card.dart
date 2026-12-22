import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../data/quiz_questions.dart';

/// Animated multiple-choice card with radio / checkbox affordances.
class QuizOptionCard extends StatelessWidget {
  const QuizOptionCard({
    super.key,
    required this.option,
    required this.letter,
    required this.selected,
    required this.dimmed,
    required this.multiSelect,
    required this.onTap,
  });

  final QuizOption option;
  final String letter;
  final bool selected;
  final bool dimmed;
  final bool multiSelect;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: '$letter. ${option.label}${option.hint.isNotEmpty ? ', ${option.hint}' : ''}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 180),
          opacity: dimmed ? 0.62 : 1,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
            decoration: BoxDecoration(
              color: selected ? scheme.primaryContainer : scheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(16),
              border: AppTheme.outlineOf(context, selected ? 2 : 1.5),
              boxShadow: selected ? AppTheme.cardShadowOf(context) : null,
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: selected ? scheme.primary : scheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(10),
                    border: AppTheme.outlineOf(context),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    selected && !multiSelect ? '✓' : letter,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: selected && !multiSelect ? 20 : 14,
                      color: selected ? scheme.onPrimary : scheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(option.emoji, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        option.label,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: selected ? scheme.onPrimaryContainer : scheme.onSurface,
                        ),
                      ),
                      if (option.hint.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          option.hint,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: selected
                                ? scheme.onPrimaryContainer.withValues(alpha: 0.8)
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (selected)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.coral,
                      borderRadius: BorderRadius.circular(7),
                      border: AppTheme.outlineOf(context, 1),
                    ),
                    child: Text(
                      'PICKED',
                      style: AppTheme.eyebrowOf(context, color: AppTheme.ink)
                          .copyWith(fontSize: 9, letterSpacing: 0.6),
                    ),
                  ),
                const SizedBox(width: 8),
                Icon(
                  multiSelect
                      ? (selected ? Icons.check_box : Icons.check_box_outline_blank)
                      : (selected ? Icons.radio_button_checked : Icons.radio_button_unchecked),
                  color: selected ? scheme.primary : scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
