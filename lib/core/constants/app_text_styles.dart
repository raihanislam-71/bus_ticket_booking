import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Centralized text styles used across the application.
abstract final class AppTextStyles {
  static TextStyle brandTitle({required double fontSize}) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      color: AppColors.white,
      letterSpacing: 0.5,
    );
  }

  static TextStyle brandTitleAccent({required double fontSize}) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      color: AppColors.orange,
      letterSpacing: 0.5,
    );
  }

  static TextStyle brandSubtitle({required double fontSize}) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w500,
      color: AppColors.white,
      letterSpacing: 0.3,
    );
  }

  static TextStyle sectionTitle({required double fontSize, Color? color}) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      color: color ?? AppColors.deepNavy,
    );
  }

  static TextStyle bodyMuted({required double fontSize, Color? color}) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w500,
      color: color ?? AppColors.textMuted,
    );
  }
}
