import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';

/// A tactile 1-5 segmented scale for mood, energy and enjoyment.
class MoodScale extends StatelessWidget {
  const MoodScale({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.lowLabel = 'Low',
    this.highLabel = 'Great',
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;
  final String lowLabel;
  final String highLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            const Spacer(),
            Text(
              '$value / 5',
              style: AppTheme.eyebrowOf(context, color: scheme.primary).copyWith(fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 1; i <= 5; i++) ...[
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: i == 5 ? 0 : 6),
                  child: InkWell(
                    key: Key('scale-$label-$i'),
                    onTap: () => onChanged(i),
                    borderRadius: BorderRadius.circular(10),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      height: 46,
                      decoration: BoxDecoration(
                        color: i == value ? scheme.primaryContainer : scheme.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(10),
                        border: AppTheme.outlineOf(context, i == value ? 2 : 1.5),
                        boxShadow: i == value ? AppTheme.cardShadowOf(context) : null,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$i',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: i == value ? scheme.onPrimaryContainer : scheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Text(lowLabel, style: AppTheme.eyebrowOf(context).copyWith(fontSize: 9)),
            const Spacer(),
            Text(highLabel, style: AppTheme.eyebrowOf(context).copyWith(fontSize: 9)),
          ],
        ),
      ],
    );
  }
}
