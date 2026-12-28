import 'package:flutter/material.dart';

import 'colors.dart';
import 'radii.dart';
import 'typography.dart';

class AppTheme {
  AppTheme._();

  static ThemeData dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.navy,
    colorScheme: const ColorScheme.dark(
      surface: AppColors.navy,
      primary: AppColors.gold,
      secondary: AppColors.teal,
      error: AppColors.error,
      onPrimary: AppColors.navyDeep,
      onSurface: AppColors.cream,
    ),
    textTheme: AppTypography.textTheme,
    // Every text field in the console gets a visible outline and a slightly
    // darker fill, so fields read as fields on both the panels and dialogs.
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.black.withValues(alpha: 0.14),
      labelStyle: AppTypography.body(color: AppColors.creamDim),
      floatingLabelStyle: AppTypography.body(color: AppColors.gold, fontWeight: FontWeight.w700),
      hintStyle: AppTypography.body(color: AppColors.cream.withValues(alpha: 0.4)),
      prefixIconColor: AppColors.creamDim,
      border: _inputBorder(AppColors.cream.withValues(alpha: 0.28)),
      enabledBorder: _inputBorder(AppColors.cream.withValues(alpha: 0.28)),
      disabledBorder: _inputBorder(AppColors.cream.withValues(alpha: 0.12)),
      focusedBorder: _inputBorder(AppColors.gold, width: 1.6),
      errorBorder: _inputBorder(AppColors.error),
      focusedErrorBorder: _inputBorder(AppColors.error, width: 1.6),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.navyDeep,
        textStyle: AppTypography.body(
          fontWeight: FontWeight.w800,
          color: AppColors.navyDeep,
        ),
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
  );

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: AppRadii.inputShape,
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
