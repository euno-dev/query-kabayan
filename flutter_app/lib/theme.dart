import 'package:flutter/material.dart';

class AppColors {
  static const ink = Color(0xFF17192D);
  static const wall = Color(0xFF252641);
  static const panel = Color(0xFF36304D);
  static const paper = Color(0xFFF4E9D6);
  static const accent = Color(0xFFF3C978);
  static const teal = Color(0xFF82C9BA);
  static const coral = Color(0xFFE9968E);
  static const lavender = Color(0xFFBE8BB9);
  static const error = Color(0xFFF17783);
  static const success = Color(0xFF91DFB2);
  static const muted = Color(0xFFC6B9D1);
  static const editorBg = Color(0xFF111525);
  static const black = Color(0xFF080915);
}

TextStyle monoStyle({double size = 15, Color color = AppColors.paper, FontWeight weight = FontWeight.normal}) {
  return TextStyle(fontFamily: 'monospace', fontSize: size, color: color, fontWeight: weight, height: 1.38);
}

TextStyle titleStyle({double size = 34, Color color = AppColors.accent}) {
  return TextStyle(fontFamily: 'Roboto', fontSize: size, color: color, fontWeight: FontWeight.w900,
    letterSpacing: .6, shadows: const [Shadow(color: AppColors.black, offset: Offset(3, 4), blurRadius: 1)]);
}

ThemeData buildTheme() {
  final base = ThemeData(brightness: Brightness.dark, useMaterial3: true);
  final textTheme = base.textTheme.apply(
    bodyColor: AppColors.paper, displayColor: AppColors.paper,
  );
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.ink,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.lavender, brightness: Brightness.dark),
    textTheme: textTheme,
    snackBarTheme: const SnackBarThemeData(backgroundColor: AppColors.wall),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: AppColors.editorBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.lavender, width: 1.5)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.accent, width: 2)),
    ),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(
      foregroundColor: AppColors.accent,
      textStyle: const TextStyle(fontFamily: 'Roboto', fontWeight: FontWeight.w700, fontSize: 16),
    )),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.paper, backgroundColor: AppColors.panel,
      side: const BorderSide(color: AppColors.accent, width: 1.5),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      textStyle: const TextStyle(fontFamily: 'Roboto', fontWeight: FontWeight.bold, fontSize: 16),
    )),
  );
}
