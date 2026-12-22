// Hobby summary card — implemented in M1.
import 'package:material_ui/material_ui.dart';

class HobbyCard extends StatelessWidget {
  const HobbyCard({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Card(child: ListTile(title: Text(title)));
}
