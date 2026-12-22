import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../models/hobby.dart';

class HobbyCard extends StatelessWidget {
  const HobbyCard({
    super.key,
    required this.hobby,
    this.onTap,
    this.reason,
    this.matchPercent,
    this.index,
  });

  final Hobby hobby;
  final VoidCallback? onTap;
  final String? reason;
  final int? matchPercent;
  final int? index;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = Color(hobby.accentHex);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(12),
                          border: AppTheme.outlineOf(context),
                        ),
                        alignment: Alignment.center,
                        child: Text(hobby.emoji, style: const TextStyle(fontSize: 27)),
                      ),
                      if (index != null)
                        Positioned(
                          left: -6,
                          top: -8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              borderRadius: BorderRadius.circular(6),
                              border: AppTheme.outlineOf(context, 1),
                            ),
                            child: Text(
                              index!.toString().padLeft(2, '0'),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: scheme.onPrimary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hobby.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          hobby.category.toUpperCase(),
                          style: AppTheme.eyebrowOf(context),
                        ),
                      ],
                    ),
                  ),
                  if (matchPercent != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.coral,
                        borderRadius: BorderRadius.circular(8),
                        border: AppTheme.outlineOf(context),
                      ),
                      child: Text(
                        '$matchPercent% MATCH',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.ink,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                hobby.tagline,
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
              ),
              if (reason != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                    border: Border(
                      left: BorderSide(color: accent, width: 4),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.auto_awesome, size: 15, color: accent),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          reason!,
                          style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Wrap(
                  spacing: 14,
                  runSpacing: 6,
                  children: [
                    _InfoChip(icon: Icons.schedule, label: '${hobby.minutesPerDay} MIN/DAY'),
                    _InfoChip(icon: Icons.savings, label: hobby.costLevel.toUpperCase()),
                    _InfoChip(icon: Icons.flag, label: '7-DAY START'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: theme.colorScheme.primary),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTheme.eyebrowOf(context, color: theme.colorScheme.onSurfaceVariant)
              .copyWith(fontSize: 10, letterSpacing: 0.8),
        ),
      ],
    );
  }
}
