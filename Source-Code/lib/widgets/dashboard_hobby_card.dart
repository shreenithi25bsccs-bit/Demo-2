import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../models/hobby.dart';
import 'favorite_button.dart';

/// A compact, print-inspired hobby card used in the dashboard grid.
class DashboardHobbyCard extends StatelessWidget {
  const DashboardHobbyCard({
    super.key,
    required this.hobby,
    required this.index,
    this.matchPercent,
    this.onTap,
  });

  final Hobby hobby;
  final int index;
  final int? matchPercent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = Color(hobby.accentHex);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 7, color: accent),
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(15, 14, 15, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(13),
                              border: AppTheme.outlineOf(context),
                            ),
                            alignment: Alignment.center,
                            child: Text(hobby.emoji, style: const TextStyle(fontSize: 26)),
                          ),
                          Positioned(
                            left: -7,
                            top: -8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppTheme.coral,
                                borderRadius: BorderRadius.circular(6),
                                border: AppTheme.outlineOf(context, 1),
                              ),
                              child: Text(
                                index.toString().padLeft(2, '0'),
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
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              hobby.category.toUpperCase(),
                              style: AppTheme.eyebrowOf(context).copyWith(fontSize: 9),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              hobby.name,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.4,
                              ),
                              maxLines: 2,
                            ),
                          ],
                        ),
                      ),
                      if (matchPercent != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            borderRadius: BorderRadius.circular(8),
                            border: AppTheme.outlineOf(context, 1),
                          ),
                          child: Text(
                            '$matchPercent%',
                            style: AppTheme.eyebrowOf(context, color: scheme.onPrimaryContainer)
                                .copyWith(fontSize: 10, letterSpacing: 0, fontWeight: FontWeight.w900),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      FavoriteButton(hobbyId: hobby.id, compact: true),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    hobby.tagline,
                    style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (matchPercent != null) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(5),
                            child: LinearProgressIndicator(
                              value: (matchPercent! / 100).clamp(0.0, 1.0),
                              minHeight: 5,
                              backgroundColor: scheme.surfaceContainer,
                              color: accent,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'MATCH',
                          style: AppTheme.eyebrowOf(context).copyWith(fontSize: 8),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _Meta(label: '${hobby.minutesPerDay} MIN'),
                      const SizedBox(width: 8),
                      _Meta(label: hobby.costLevel.toUpperCase()),
                      const Spacer(),
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: AppTheme.coral,
                          borderRadius: BorderRadius.circular(9),
                          border: AppTheme.outlineOf(context, 1),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(Icons.arrow_forward, size: 16, color: AppTheme.ink),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        label,
        style: AppTheme.eyebrowOf(context).copyWith(fontSize: 9, letterSpacing: 0.7),
      ),
    );
  }
}
