import 'package:flutter/material.dart';

class AppColors {
  static const bg = Color(0xFFF7F8FC);
  static const surface = Color(0xFFFFFFFF);
  static const ink = Color(0xFF182136);
  static const muted = Color(0xFF7B8498);
  static const line = Color(0xFFE9ECF3);
  static const primary = Color(0xFF665BD4);
  static const primaryDark = Color(0xFF5146B8);
  static const soft = Color(0xFFEFEDFF);
  static const green = Color(0xFF219B72);
  static const greenSoft = Color(0xFFE9F7F1);
  static const red = Color(0xFFC65353);
  static const redSoft = Color(0xFFFFF0F0);
  static const welcomeCard = Color(0xFF252344);
  static const welcomeEyebrow = Color(0xFFAAA6DC);
  static const welcomeSub = Color(0xFFCBC9DF);
  static const ringTrack = Color(0x38FFFFFF);
  static const ringAccent = Color(0xFFAAA2FF);
  static const barTrack = Color(0xFFF0EFF8);
  static const barFill = Color(0xFF958CE9);
  static const historyTrack = Color(0xFFF0F1F6);
}

class AppTheme {
  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        surface: AppColors.surface,
        onSurface: AppColors.ink,
      ),
      fontFamily: 'Poppins',
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: AppColors.ink, fontSize: 14),
        bodySmall: TextStyle(color: AppColors.muted, fontSize: 12),
      ),
    );
  }
}
