// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app_colors.dart';

/// Centralized application theme configuration and adaptive color helpers.
abstract final class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.scaffoldLight,
      cardColor: AppColors.white,
      dividerColor: const Color(0xFFE8EEF7),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.scaffoldLight,
        surfaceTintColor: AppColors.scaffoldLight,
        foregroundColor: AppColors.deepNavy,
        elevation: 0,
      ),
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.navy,
        brightness: Brightness.light,
        primary: AppColors.navy,
        secondary: AppColors.orange,
        surface: AppColors.white,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.scaffoldDark,
      cardColor: AppColors.cardDark,
      dividerColor: AppColors.borderDark,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.scaffoldDark,
        surfaceTintColor: AppColors.scaffoldDark,
        foregroundColor: AppColors.textLight,
        elevation: 0,
      ),
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.navy,
        brightness: Brightness.dark,
        primary: AppColors.paleBlue,
        secondary: AppColors.orange,
        surface: AppColors.cardDark,
        error: const Color(0xFFFF6B6B),
      ),
    );
  }

  /// Resolves dark mode using Flutter's Theme (avoiding material_ui Theme shadowing).
  static bool isDark(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark || Get.isDarkMode;
  }

  static Color scaffoldBg(BuildContext context) =>
      isDark(context) ? AppColors.scaffoldDark : AppColors.scaffoldLight;

  static Color cardBg(BuildContext context) =>
      isDark(context) ? AppColors.cardDark : AppColors.white;

  static Color titleColor(BuildContext context) =>
      isDark(context) ? AppColors.textLight : AppColors.deepNavy;

  static Color mutedColor(BuildContext context) =>
      isDark(context) ? AppColors.textMutedDark : AppColors.textMuted;

  static Color borderColor(BuildContext context) =>
      isDark(context) ? AppColors.borderDark : const Color(0xFFEDF2F8);

  static Color iconColor(BuildContext context) =>
      isDark(context) ? AppColors.paleBlue : AppColors.navy;
}
