import 'package:flutter/material.dart';

const gameFontFamily = 'Silkscreen';
const sqlFontFamily = 'Consolas';
const sqlFallback = ['Courier New', 'monospace'];

class AppColors {
  static const ink = Color(0xFF18242B);
  static const wall = Color(0xFF283138);
  static const panel = Color(0xFF323F45);
  static const paper = Color(0xFFF3EEE5);
  static const uniformTeal = Color(0xFF365E65);
  static const seafoam = Color(0xFFA4C9C5);
  static const muted = Color(0xFFB8C4C3);
  static const rule = Color(0xFF536267);
  static const coral = Color(0xFFE6A4A1);
  static const error = coral;
  static const success = seafoam;
  static const accent = seafoam;
  static const teal = seafoam;
  static const editorBg = Color(0xFF131E23);
  static const black = Color(0xFF0F171B);
  static const glass = Color(0x9918242B);
  static const glassEdge = Color(0x448FB7B4);
  static const glassHover = Color(0xB0365E65);
}

TextStyle monoStyle({
  double size = 15,
  Color color = AppColors.paper,
  FontWeight weight = FontWeight.normal,
}) {
  return TextStyle(
    fontFamily: gameFontFamily,
    fontSize: size,
    color: color,
    fontWeight: weight,
    height: 1.38,
  );
}

TextStyle sqlStyle({
  double size = 15,
  Color color = AppColors.paper,
  FontWeight weight = FontWeight.normal,
}) => TextStyle(
  fontFamily: sqlFontFamily,
  fontFamilyFallback: sqlFallback,
  fontSize: size,
  color: color,
  fontWeight: weight,
  height: 1.38,
);

TextStyle titleStyle({double size = 34, Color color = AppColors.accent}) {
  return TextStyle(
    fontFamily: gameFontFamily,
    fontSize: size,
    color: color,
    fontWeight: FontWeight.w900,
    letterSpacing: .6,
    shadows: const [
      Shadow(color: AppColors.black, offset: Offset(3, 4), blurRadius: 1),
    ],
  );
}

ThemeData buildTheme() {
  const scheme = ColorScheme.dark(
    primary: AppColors.seafoam,
    onPrimary: AppColors.ink,
    secondary: AppColors.seafoam,
    onSecondary: AppColors.ink,
    tertiary: AppColors.paper,
    onTertiary: AppColors.ink,
    primaryContainer: AppColors.uniformTeal,
    onPrimaryContainer: AppColors.paper,
    secondaryContainer: AppColors.uniformTeal,
    onSecondaryContainer: AppColors.paper,
    surface: AppColors.wall,
    onSurface: AppColors.paper,
    onSurfaceVariant: AppColors.muted,
    surfaceContainerLowest: AppColors.editorBg,
    surfaceContainerLow: AppColors.ink,
    surfaceContainer: AppColors.wall,
    surfaceContainerHigh: AppColors.panel,
    surfaceContainerHighest: AppColors.panel,
    surfaceTint: Colors.transparent,
    outline: AppColors.rule,
    outlineVariant: AppColors.rule,
    error: AppColors.error,
    onError: AppColors.ink,
    inverseSurface: AppColors.paper,
    onInverseSurface: AppColors.ink,
  );
  final base = ThemeData(
    fontFamily: gameFontFamily,
    colorScheme: scheme,
    useMaterial3: true,
  );
  final textTheme = base.textTheme.apply(
    bodyColor: AppColors.paper,
    displayColor: AppColors.paper,
  );
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.ink,
    dividerColor: AppColors.rule,
    textTheme: textTheme,
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.wall,
      contentTextStyle: TextStyle(color: AppColors.paper),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: AppColors.editorBg,
      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: UnderlineInputBorder(borderSide: BorderSide.none),
      enabledBorder: UnderlineInputBorder(borderSide: BorderSide.none),
      focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: AppColors.seafoam),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.glassHover,
        side: const BorderSide(color: AppColors.glassEdge),
        foregroundColor: AppColors.paper,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.accent,
        textStyle: const TextStyle(
          fontFamily: gameFontFamily,
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.paper,
        backgroundColor: AppColors.glass,
        side: const BorderSide(color: AppColors.glassEdge),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(
          fontFamily: gameFontFamily,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    ),
  );
}
