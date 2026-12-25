import 'package:material_ui/material_ui.dart';

class ThemeColors {
  static const primary = Color(0xFFFFFFFF);
  static const accent = Color(0xFFF4F7F9);
  static const secondary = Color(0xFF675BC3);
  static const red = Color(0xFFE04C4C);
  static const blue = Color(0xFF2667FF);
  static const black = Color(0xFF252323);
  static const green = Color(0xFF04BD3B);

  // Dark palette
  static const darkSurface = Color(0xFF1E1D26);
  static const darkBackground = Color(0xFF14131A);
  static const darkText = Color(0xFFF2F2F7);
  static const darkSecondary = Color(0xFF8378E0);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color background(BuildContext context) =>
      isDark(context) ? darkBackground : accent;

  static Color surface(BuildContext context) =>
      isDark(context) ? darkSurface : primary;

  static Color onSurface(BuildContext context) =>
      isDark(context) ? darkText : black;

  static Color accentPurple(BuildContext context) =>
      isDark(context) ? darkSecondary : secondary;

  static Color muted(BuildContext context, [double lightAlpha = 0.55]) =>
      onSurface(context).withValues(alpha: isDark(context) ? 0.65 : lightAlpha);

  static Color border(BuildContext context, [double lightAlpha = 0.16]) =>
      isDark(context)
          ? Colors.white.withValues(alpha: 0.12)
          : black.withValues(alpha: lightAlpha);
}

ThemeData buildLightTheme() {
  return ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: ThemeColors.accent,
    colorScheme: ColorScheme.fromSeed(
      seedColor: ThemeColors.secondary,
      brightness: Brightness.light,
    ),
    fontFamily: "Jost",
    fontFamilyFallback: const ["Arial"],
  );
}

ThemeData buildDarkTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: ThemeColors.darkBackground,
    colorScheme: ColorScheme.fromSeed(
      seedColor: ThemeColors.darkSecondary,
      brightness: Brightness.dark,
      surface: ThemeColors.darkSurface,
    ),
    fontFamily: "Jost",
    fontFamilyFallback: const ["Arial"],
  );
}
