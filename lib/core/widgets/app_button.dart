import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_theme.dart';

enum AppButtonVariant { primary, secondary }

class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.expand = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final bool isDark = AppTheme.isDark(context);
    final backgroundColor = switch (variant) {
      AppButtonVariant.primary => isDark ? AppColors.blue : AppColors.navy,
      AppButtonVariant.secondary => AppColors.blue,
    };

    final button = icon == null
        ? FilledButton(
            onPressed: onPressed,
            style: _buttonStyle(backgroundColor),
            child: Text(label),
          )
        : FilledButton.icon(
            onPressed: onPressed,
            style: _buttonStyle(backgroundColor),
            icon: Icon(icon),
            label: Text(label),
          );

    return SizedBox(width: expand ? double.infinity : null, child: button);
  }

  ButtonStyle _buttonStyle(Color backgroundColor) {
    return FilledButton.styleFrom(
      backgroundColor: backgroundColor,
      foregroundColor: AppColors.white,
      disabledBackgroundColor: backgroundColor.withValues(alpha: 0.45),
      disabledForegroundColor: AppColors.white.withValues(alpha: 0.8),
      minimumSize: const Size(0, 52),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
    );
  }
}
