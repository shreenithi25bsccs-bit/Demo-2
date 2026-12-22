// Root MaterialApp — implemented in M1.
import 'package:material_ui/material_ui.dart';
import 'navigation.dart';
import 'theme.dart';

class HobbyHuntApp extends StatelessWidget {
  const HobbyHuntApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'HobbyHunt',
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        home: const AppNavigation(),
      );
}
