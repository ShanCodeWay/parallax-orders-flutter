import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
        ),
        textTheme: TextTheme(
          headlineMedium: AppTextStyles.heading,
          titleLarge: AppTextStyles.title,
          bodyLarge: AppTextStyles.body,
          labelLarge: AppTextStyles.label,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
            borderSide: const BorderSide(
              color: AppColors.border,
              width: AppSpacing.inputBorderWidth,
            ),
          ),
        ),
      );
}