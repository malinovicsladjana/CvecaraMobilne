import 'package:flutter/material.dart';
import 'package:cvecara/consts/app_colors.dart';

class Style {
  static ThemeData themeData() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.rose,
      brightness: Brightness.light,
      surface: AppColors.ivory,
    );

    return ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.ivory,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.ink,
        foregroundColor: AppColors.ivory,
        centerTitle: true,
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: AppColors.ink,
          fontFamily: 'serif',
          fontWeight: FontWeight.w500,
        ),
        bodyLarge: TextStyle(color: AppColors.ink),
        bodyMedium: TextStyle(color: AppColors.mutedInk),
      ),
      useMaterial3: true,
    );
  }
}
