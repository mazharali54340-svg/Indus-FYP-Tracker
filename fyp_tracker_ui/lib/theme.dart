import 'package:flutter/material.dart';

// One place for colours and spacing so every screen looks the same.
class AppColors {
  static const navy = Color(0xFF1F3864);
  static const lightBlue = Color(0xFFEDF0F8);
  static const upcoming = Color(0xFFC6E0B4);
  static const dueSoon = Color(0xFFFFE699);
  static const overdue = Color(0xFFF4B6B6);
  static const completed = Color(0xFFD9D9D9);
  static const approve = Color(0xFF548235);
  static const reject = Color(0xFFC00000);
}

// Spacing scale: 8 / 16 / 24 dp used everywhere.
class AppSpacing {
  static const double s = 8;
  static const double m = 16;
  static const double l = 24;
}

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.navy)
        .copyWith(primary: AppColors.navy),
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.navy,
      foregroundColor: Colors.white,
      centerTitle: true,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.navy,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
    ),
  );
}
