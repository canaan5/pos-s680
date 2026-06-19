import 'package:flutter/material.dart';
import 'colors.dart';
import 'typography.dart';
import 'spacing.dart';
import 'radius.dart';

class AppTheme {
  AppTheme._();

  static ColorScheme get lightColorScheme => const ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primaryDefault,
    onPrimary: AppColors.neutralWhite,
    primaryContainer: AppColors.primary50,
    onPrimaryContainer: AppColors.primary900,
    secondary: AppColors.secondaryDefault,
    onSecondary: AppColors.neutralWhite,
    error: AppColors.primaryDefault,
    onError: AppColors.neutralWhite,
    surface: AppColors.neutralWhite,
    onSurface: AppColors.neutralDefault,
    outline: AppColors.neutral700,
  );

  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    colorScheme: lightColorScheme,
    scaffoldBackgroundColor: AppColors.neutralWhite,
    textTheme: TextTheme(
      displayLarge: AppTypography.displayLgBold,
      displaySmall: AppTypography.displaySmBold,
      headlineMedium: AppTypography.headingH5Bold,
      bodyLarge: AppTypography.bodyLgRegular,
      bodyMedium: AppTypography.bodyMdMedium,
      bodySmall: AppTypography.bodySmRegular,
      labelLarge: AppTypography.bodyMdBold,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.neutralWhite,
      elevation: 0,
      titleTextStyle: AppTypography.headingH5Bold.copyWith(
        color: AppColors.neutralDefault,
      ),
      iconTheme: const IconThemeData(color: AppColors.neutralDefault),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryDefault,
        foregroundColor: AppColors.neutralWhite,
        textStyle: AppTypography.bodyMdBold,
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.sm,
          horizontal: AppSpacing.md,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(AppRadius.md),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      // No global fill — inputs rely on their own container background
      // (matches the personal app, which applies no global input theme).
      // Previously `filled: true, fillColor: primary50` tinted every field pink.
      filled: false,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(AppRadius.md),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.all(AppSpacing.md),
    ),
  );
}
