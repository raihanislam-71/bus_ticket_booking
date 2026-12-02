import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';

/// Rounded card-style text input field used across auth screens.
class LoginInputField extends StatelessWidget {
  const LoginInputField({
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.suffixIcon,
    this.maxLength,
    super.key,
  });

  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final bool obscureText;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final Widget? suffixIcon;
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    final List<TextInputFormatter> formatters = [];
    if (maxLength != null) {
      formatters.add(LengthLimitingTextInputFormatter(maxLength));
    }
    if (keyboardType == TextInputType.phone ||
        keyboardType == TextInputType.number) {
      formatters.add(FilteringTextInputFormatter.digitsOnly);
    }

    final bool isDark = AppTheme.isDark(context);
    final Color cardColor = isDark ? AppColors.cardDark : AppColors.white;
    final Color textColor = isDark ? AppColors.textLight : AppColors.deepNavy;
    final Color mutedColor =
        isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final Color errorColor =
        isDark ? const Color(0xFFFF7B7B) : AppColors.dangerRed;
    final BorderSide defaultBorderSide = isDark
        ? const BorderSide(color: AppColors.borderDark, width: 1)
        : BorderSide(color: AppColors.navy.withValues(alpha: 0.08), width: 1);

    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      inputFormatters: formatters.isNotEmpty ? formatters : null,
      style: TextStyle(
        color: textColor,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: cardColor,
        hintText: hintText,
        hintStyle: TextStyle(color: mutedColor, fontSize: 15),
        prefixIcon: Icon(prefixIcon, color: textColor, size: 22),
        suffixIcon: suffixIcon,
        errorStyle: TextStyle(
          color: errorColor,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: defaultBorderSide,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: defaultBorderSide,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: isDark ? AppColors.paleBlue : AppColors.blue,
            width: 1.4,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: errorColor, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: errorColor, width: 1.4),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
      ),
    );
  }
}
