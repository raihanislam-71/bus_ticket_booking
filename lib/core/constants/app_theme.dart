// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Centralized application theme configuration.
abstract final class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.deepNavy,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.navy,
        primary: AppColors.navy,
        secondary: AppColors.orange,
      ),
    );
  }
}
