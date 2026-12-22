import 'package:material_ui/material_ui.dart';

/// "Sunlit Field Guide" visual style: ink outlines, marigold highlights,
/// coral stamps and crisp paper surfaces — a lively alternative to soft sage.
class AppTheme {
  static const Color ink = Color(0xFF1D2B4F);
  static const Color paper = Color(0xFFFFFDF4);
  static const Color marigold = Color(0xFFFFC857);
  static const Color coral = Color(0xFFF26D5B);
  static const Color seaGlass = Color(0xFF2A9D8F);
  static const Color midnight = Color(0xFF121A2E);

  static ThemeData light() => _build(
        ColorScheme.fromSeed(
          seedColor: ink,
          brightness: Brightness.light,
          surfaceTint: ink,
        ).copyWith(
          primary: ink,
          onPrimary: paper,
          primaryContainer: marigold,
          onPrimaryContainer: ink,
          secondary: coral,
          onSecondary: ink,
          secondaryContainer: const Color(0xFFFFE1D9),
          onSecondaryContainer: ink,
          tertiary: seaGlass,
          onTertiary: paper,
          tertiaryContainer: const Color(0xFFD8F3EC),
          onTertiaryContainer: ink,
          surface: paper,
          onSurface: ink,
          surfaceContainerLowest: Colors.white,
          surfaceContainerLow: const Color(0xFFFFF9EA),
          surfaceContainer: const Color(0xFFFFF1D6),
          surfaceContainerHigh: const Color(0xFFFFE8BE),
          onSurfaceVariant: const Color(0xFF4E5A7A),
          outline: ink,
          outlineVariant: const Color(0xFFC4C9DA),
          error: const Color(0xFFC43E37),
        ),
        isDark: false,
      );

  static ThemeData dark() => _build(
        ColorScheme.fromSeed(
          seedColor: marigold,
          brightness: Brightness.dark,
          surfaceTint: marigold,
        ).copyWith(
          primary: marigold,
          onPrimary: midnight,
          primaryContainer: const Color(0xFF2D3D66),
          onPrimaryContainer: const Color(0xFFFFE6A8),
          secondary: const Color(0xFFFF8A75),
          onSecondary: midnight,
          secondaryContainer: const Color(0xFF4A2F35),
          onSecondaryContainer: const Color(0xFFFFDED7),
          tertiary: const Color(0xFF68D2BE),
          onTertiary: midnight,
          tertiaryContainer: const Color(0xFF1F4A48),
          onTertiaryContainer: const Color(0xFFD4F6EE),
          surface: midnight,
          onSurface: const Color(0xFFF5F0E4),
          surfaceContainerLowest: const Color(0xFF0C1324),
          surfaceContainerLow: const Color(0xFF1A2540),
          surfaceContainer: const Color(0xFF223054),
          surfaceContainerHigh: const Color(0xFF2C3C66),
          onSurfaceVariant: const Color(0xFFBCC6DE),
          outline: const Color(0xFF64759F),
          outlineVariant: const Color(0xFF38486F),
        ),
        isDark: true,
      );

  static ThemeData _build(ColorScheme scheme, {required bool isDark}) {
    final border = BorderSide(
      color: isDark ? scheme.outline.withValues(alpha: 0.75) : scheme.outline,
      width: 1.5,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLowest,
        elevation: 0,
        margin: EdgeInsets.zero,
        shadowColor: isDark ? Colors.black : ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: border),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        indicatorColor: scheme.primaryContainer,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(88, 50),
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          side: border,
          shadowColor: isDark ? Colors.black : ink,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 46),
          foregroundColor: scheme.onSurface,
          side: border,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainer,
        selectedColor: scheme.primaryContainer,
        labelStyle: TextStyle(color: scheme.onSurface, fontWeight: FontWeight.w700, fontSize: 12),
        side: border,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: border),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: border),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: border),
      ),
    );
  }

  /// Crisp ink outline used by custom decorative panels.
  static BoxBorder outlineOf(BuildContext context, [double width = 1.5]) {
    final scheme = Theme.of(context).colorScheme;
    return Border.all(color: scheme.outline, width: width);
  }

  /// Offset print-like shadow for hero panels and stamps.
  static List<BoxShadow> cardShadowOf(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: isDark ? Colors.black.withValues(alpha: 0.45) : ink.withValues(alpha: 0.2),
        offset: const Offset(4, 5),
        blurRadius: 0,
      ),
    ];
  }

  /// Uppercase tracked label used for section eyebrows and stamps.
  static TextStyle eyebrowOf(BuildContext context, {Color? color}) =>
      Theme.of(context).textTheme.labelSmall!.copyWith(
            color: color ?? Theme.of(context).colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
          );
}
