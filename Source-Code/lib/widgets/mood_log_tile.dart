import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../data/hobby_catalog.dart';
import '../models/mood_log.dart';

class MoodLogTile extends StatelessWidget {
  const MoodLogTile({super.key, required this.log, required this.onDelete});

  final MoodLog log;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hobby = findHobbyById(log.hobbyId);
    final lift = log.moodLift;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(hobby?.emoji ?? '✨', style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hobby?.name ?? log.hobbyId,
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        'DAY ${log.dayNumber} · ${log.timestamp.toLocal().toString().split(' ').first}',
                        style: AppTheme.eyebrowOf(context).copyWith(fontSize: 9),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: lift > 0 ? scheme.primaryContainer : scheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(8),
                    border: AppTheme.outlineOf(context),
                  ),
                  child: Text(
                    lift == 0 ? 'STEADY' : '${lift > 0 ? '+' : ''}$lift MOOD',
                    style: AppTheme.eyebrowOf(context, color: scheme.onSurface).copyWith(fontSize: 10),
                  ),
                ),
                IconButton(
                  tooltip: 'Delete check-in',
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                _Stat(label: 'MOOD', value: '${log.moodBefore}→${log.moodAfter}'),
                _Stat(label: 'ENERGY', value: '${log.energy}/5'),
                _Stat(label: 'ENJOY', value: '${log.enjoyment}/5'),
              ],
            ),
            if (log.tags.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                children: [
                  for (final tag in log.tags)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        tag.toUpperCase(),
                        style: AppTheme.eyebrowOf(context).copyWith(fontSize: 9),
                      ),
                    ),
                ],
              ),
            ],
            if (log.note != null) ...[
              const SizedBox(height: 8),
              Text(log.note!, style: theme.textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: AppTheme.eyebrowOf(context).copyWith(fontSize: 9)),
        const SizedBox(width: 4),
        Text(value, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
      ],
    );
  }
}
