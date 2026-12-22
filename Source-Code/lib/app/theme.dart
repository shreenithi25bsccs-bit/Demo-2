// Calm & warm Material 3 light/dark themes — implemented in M1.
import 'package:material_ui/material_ui.dart';

class AppTheme {
  static ThemeData light() => ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6B8E6B)));
  static ThemeData dark() => ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6B8E6B), brightness: Brightness.dark));
}
