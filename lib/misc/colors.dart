import 'package:material_ui/material_ui.dart';

class ThemeColors {
  static const primary = Color(0xFFFFFFFF);
  static const accent = Color(0xFFF4F7F9);
  static const secondary = Color(0xFF675BC3);
  static const red = Color(0xFFE04C4C);
  static const blue = Color(0xFF2667FF);
  static const black = Color(0xFF252323);
  static const green = Color(0xFF04BD3B);

  // Dark palette (Slate Indigo)
  static const darkBackground = Color(0xFF0F1016);
  static const darkSurface = Color(0xFF181A24);
  static const darkInput = Color(0xFF11131B);
  static const darkElevated = Color(0xFF222534);
  static const darkBorder = Color(0xFF2B3042);
  static const darkText = Color(0xFFE8EAF2);
  static const darkMuted = Color(0xFF9CA3B8);
  static const darkHint = Color(0xFF6E768E);
  static const darkSecondary = Color(0xFF8F85EC);
  static const darkBlue = Color(0xFF5B8DEF);
  static const darkGreen = Color(0xFF34C769);
  static const darkRed = Color(0xFFEC6A6A);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color background(BuildContext context) =>
      isDark(context) ? darkBackground : accent;

  static Color surface(BuildContext context) =>
      isDark(context) ? darkSurface : primary;

  static Color inputFill(BuildContext context) =>
      isDark(context) ? darkInput : primary;

  static Color elevated(BuildContext context) =>
      isDark(context) ? darkElevated : accent;

  static Color onSurface(BuildContext context) =>
      isDark(context) ? darkText : black;

  static Color accentPurple(BuildContext context) =>
      isDark(context) ? darkSecondary : secondary;

  static Color accentBlue(BuildContext context) =>
      isDark(context) ? darkBlue : blue;

  static Color accentGreen(BuildContext context) =>
      isDark(context) ? darkGreen : green;

  static Color accentRed(BuildContext context) =>
      isDark(context) ? darkRed : red;

  static Color muted(BuildContext context, [double lightAlpha = 0.55]) =>
      isDark(context) ? darkMuted : black.withValues(alpha: lightAlpha);

  static Color hint(BuildContext context, [double lightAlpha = 0.40]) =>
      isDark(context) ? darkHint : black.withValues(alpha: lightAlpha);

  static Color border(BuildContext context, [double lightAlpha = 0.16]) =>
      isDark(context) ? darkBorder : black.withValues(alpha: lightAlpha);

  static Color shadow(BuildContext context, [double lightAlpha = 0.18]) =>
      isDark(context)
          ? Colors.transparent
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
