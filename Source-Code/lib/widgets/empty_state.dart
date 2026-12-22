// Gentle empty state — implemented in M6.
import 'package:material_ui/material_ui.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Center(child: Text(title));
}
