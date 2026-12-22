import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../models/hobby.dart';
import 'favorite_button.dart';

/// A print-inspired recommendation card with a coloured header band,
/// numbered stamp, match seal, reason callout and quick facts.
class HobbyCard extends StatelessWidget {
  const HobbyCard({
    super.key,
    required this.hobby,
    this.onTap,
    this.reason,
    this.reasons,
    this.matchPercent,
    this.index,
  });

  final Hobby hobby;
  final VoidCallback? onTap;
  final String? reason;
  final List<String>? reasons;
  final int? matchPercent;
  final int? index;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = Color(hobby.accentHex);
    final highlights = reasons ?? (reason == null ? const <String>[] : [reason!]);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: 7, color: accent),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                border: Border(
                  bottom: BorderSide(color: scheme.outline, width: 1),
                ),
              ),
              child: Row(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(14),
                          border: AppTheme.outlineOf(context, 1.5),
                        ),
                        alignment: Alignment.center,
                        child: Text(hobby.emoji, style: const TextStyle(fontSize: 30)),
                      ),
                      if (index != null)
                        Positioned(
                          left: -7,
                          top: -9,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppTheme.coral,
                              borderRadius: BorderRadius.circular(7),
                              border: AppTheme.outlineOf(context, 1),
                            ),
                            child: Text(
                              index!.toString().padLeft(2, '0'),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: AppTheme.ink,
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
                        Row(
                          children: [
                            Text(
                              hobby.category.toUpperCase(),
                              style: AppTheme.eyebrowOf(context).copyWith(fontSize: 9),
                            ),
                            if (index == 1) ...[
                              const SizedBox(width: 7),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: scheme.primary,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Text(
                                  'TOP PICK',
                                  style: AppTheme.eyebrowOf(context, color: scheme.onPrimary)
                                      .copyWith(fontSize: 8, letterSpacing: 0.6),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          hobby.name,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (matchPercent != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(11),
                        border: AppTheme.outlineOf(context, 1.5),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '$matchPercent%',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.4,
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                          Text(
                            'MATCH',
                            style: AppTheme.eyebrowOf(context, color: scheme.onPrimaryContainer)
                                .copyWith(fontSize: 7, letterSpacing: 0.7),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  FavoriteButton(hobbyId: hobby.id),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hobby.tagline,
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  if (matchPercent != null) ...[
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: LinearProgressIndicator(
                        value: (matchPercent! / 100).clamp(0.0, 1.0),
                        minHeight: 6,
                        backgroundColor: scheme.surfaceContainer,
                        color: accent,
                      ),
                    ),
                  ],
                  if (highlights.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(11),
                        border: Border(left: BorderSide(color: accent, width: 4)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.auto_awesome, size: 14, color: accent),
                              const SizedBox(width: 6),
                              Text(
                                'WHY THIS FITS YOU',
                                style: AppTheme.eyebrowOf(context).copyWith(fontSize: 9),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          for (final highlight in highlights.take(2)) ...[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('• ', style: TextStyle(color: accent, fontWeight: FontWeight.w900)),
                                Expanded(
                                  child: Text(
                                    highlight,
                                    style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                          ],
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(10),
                      border: AppTheme.outlineOf(context, 1),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: 12,
                            runSpacing: 6,
                            children: [
                              _InfoChip(icon: Icons.schedule, label: '${hobby.minutesPerDay} MIN/DAY'),
                              _InfoChip(icon: Icons.savings, label: hobby.costLevel.toUpperCase()),
                              _InfoChip(icon: Icons.flag, label: '7-DAY START'),
                            ],
                          ),
                        ),
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: AppTheme.coral,
                            borderRadius: BorderRadius.circular(8),
                            border: AppTheme.outlineOf(context, 1),
                          ),
                          alignment: Alignment.center,
                          child: const Icon(Icons.arrow_forward, size: 16, color: AppTheme.ink),
                        ),
                      ],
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
