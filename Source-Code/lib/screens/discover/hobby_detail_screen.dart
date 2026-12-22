import 'package:material_ui/material_ui.dart';

import '../../models/hobby.dart';

class HobbyDetailScreen extends StatelessWidget {
  const HobbyDetailScreen({super.key, required this.hobby});

  final Hobby hobby;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(hobby.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(hobby.emoji, style: const TextStyle(fontSize: 36)),
                  const SizedBox(height: 8),
                  Text(hobby.tagline, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Text(hobby.description, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Cheap starter list and 7-day challenge coming in M3.', style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
