// lib/config/theme.dart
import 'package:flutter/material.dart';
import 'constants.dart';

class AppTheme {
  static ThemeData get light => ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.blanc,
    primaryColor: AppColors.noir,
    colorScheme: const ColorScheme.light(
      primary: AppColors.noir,
      secondary: AppColors.or,
      surface: AppColors.blanc,
      error: AppColors.rouge,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.noir,
      foregroundColor: AppColors.blanc,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: AppColors.blanc,
        fontSize: 18,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.5,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.grisClair,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        borderSide: const BorderSide(color: AppColors.or, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.noir,
        foregroundColor: AppColors.or,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        ),
        textStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    ),
    drawerTheme: const DrawerThemeData(
      backgroundColor: AppColors.noir,
    ),
    textTheme: const TextTheme(
      bodyMedium: TextStyle(color: AppColors.noir),
    ),
  );

  static ThemeData get dark => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.noir,
    primaryColor: AppColors.noir,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.or,
      secondary: AppColors.or,
      surface: AppColors.grisDark,
      error: AppColors.rouge,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.noir,
      foregroundColor: AppColors.blanc,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: AppColors.blanc,
        fontSize: 18,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.5,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.grisDark,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        borderSide: const BorderSide(color: AppColors.or, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.or,
        foregroundColor: AppColors.noir,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        ),
        textStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    ),
    drawerTheme: const DrawerThemeData(
      backgroundColor: AppColors.noir,
    ),
    textTheme: const TextTheme(
      bodyMedium: TextStyle(color: AppColors.blanc),
    ),
  );
}