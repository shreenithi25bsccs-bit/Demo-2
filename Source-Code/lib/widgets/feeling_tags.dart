import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';

const List<String> feelingTags = [
  'calm',
  'proud',
  'curious',
  'playful',
  'relieved',
  'focused',
  'energised',
  'tired',
  'overwhelmed',
  'connected',
];

class FeelingTags extends StatelessWidget {
  const FeelingTags({
    super.key,
    required this.selected,
    required this.onToggle,
  });

  final Set<String> selected;
  final void Function(String tag) onToggle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final tag in feelingTags) ...[
          InkWell(
            onTap: () => onToggle(tag),
            borderRadius: BorderRadius.circular(10),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(
                color: selected.contains(tag) ? scheme.primary : scheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(10),
                border: AppTheme.outlineOf(context),
              ),
              child: Text(
                tag.toUpperCase(),
                style: AppTheme.eyebrowOf(
                  context,
                  color: selected.contains(tag) ? scheme.onPrimary : scheme.onSurface,
                ).copyWith(fontSize: 10, letterSpacing: 0.6),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
