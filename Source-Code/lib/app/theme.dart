import 'package:material_ui/material_ui.dart';

/// Calm & warm Material 3 palette: soft sage, cream, and terracotta accents.
class AppTheme {
  static const Color sageSeed = Color(0xFF5F7F63);
  static const Color creamTint = Color(0xFFF7F3EC);
  static const Color darkTint = Color(0xFF1E2420);
  static const Color terracotta = Color(0xFFC27D52);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: sageSeed,
      brightness: Brightness.light,
      surfaceTint: sageSeed,
    ).copyWith(
      surface: creamTint,
      onSurface: const Color(0xFF263028),
      surfaceContainerLowest: const Color(0xFFFFFCF7),
      surfaceContainerLow: const Color(0xFFFBF7F0),
      surfaceContainer: const Color(0xFFF4EFE6),
      primary: const Color(0xFF3F6548),
      tertiary: terracotta,
    );
    return _build(scheme);
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: sageSeed,
      brightness: Brightness.dark,
      surfaceTint: const Color(0xFF9CC2A1),
    ).copyWith(
      surface: darkTint,
      surfaceContainerLowest: const Color(0xFF171C18),
      surfaceContainerLow: const Color(0xFF222A24),
      surfaceContainer: const Color(0xFF29322B),
      primary: const Color(0xFFA8D0AC),
      tertiary: const Color(0xFFE5A77D),
    );
    return _build(scheme);
  }

  static ThemeData _build(ColorScheme scheme) => ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: scheme.surface,
        cardTheme: CardThemeData(
          color: scheme.surfaceContainerLow,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: scheme.surfaceContainerLow,
          indicatorColor: scheme.primaryContainer,
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        chipTheme: ChipThemeData(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          side: BorderSide.none,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: scheme.surfaceContainer,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
          ),
        ),
      );
}
