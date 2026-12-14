import 'package:flutter/material.dart';
import 'package:cvecara/consts/app_colors.dart';

class Style {
  static ThemeData themeData({Brightness brightness = Brightness.light}) {
    final isDark = brightness == Brightness.dark;
    final background = isDark ? const Color(0xFF171513) : AppColors.ivory;
    final surface = isDark ? const Color(0xFF25221F) : Colors.white;
    final foreground = isDark ? AppColors.ivory : AppColors.ink;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.rose,
      brightness: brightness,
      surface: background,
    );

    return ThemeData(
      colorScheme: colorScheme,
      brightness: brightness,
      scaffoldBackgroundColor: background,
      cardColor: surface,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.ink,
        foregroundColor: AppColors.ivory,
        centerTitle: true,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        labelStyle: TextStyle(color: foreground),
        hintStyle: TextStyle(color: foreground.withValues(alpha: 0.65)),
      ),
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          color: foreground,
          fontFamily: 'serif',
          fontWeight: FontWeight.w500,
        ),
        titleLarge: TextStyle(color: foreground),
        titleMedium: TextStyle(color: foreground),
        bodyLarge: TextStyle(color: foreground),
        bodyMedium: TextStyle(
          color: isDark ? const Color(0xFFD0C9C1) : AppColors.mutedInk,
        ),
      ),
      useMaterial3: true,
    );
  }
}
