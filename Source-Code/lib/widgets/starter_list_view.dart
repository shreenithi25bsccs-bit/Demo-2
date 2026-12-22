import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../models/hobby.dart';
import 'section_header.dart';

class StarterListView extends StatelessWidget {
  const StarterListView({super.key, required this.items, this.estimatedTotal});

  final List<StarterItem> items;
  final String? estimatedTotal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Cheap starter list',
          subtitle: estimatedTotal != null ? 'ESTIMATED TOTAL: $estimatedTotal' : 'USE WHAT YOU ALREADY HAVE',
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  ListTile(
                    leading: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(8),
                        border: AppTheme.outlineOf(context),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${i + 1}'.padLeft(2, '0'),
                        style: TextStyle(fontWeight: FontWeight.w900, color: scheme.onPrimaryContainer),
                      ),
                    ),
                    title: Text(items[i].name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        items[i].cost.toUpperCase(),
                        style: AppTheme.eyebrowOf(context).copyWith(fontSize: 10),
                      ),
                    ),
                  ),
                  if (i < items.length - 1)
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
