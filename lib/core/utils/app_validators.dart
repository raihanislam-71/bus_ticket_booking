import 'package:get/get.dart';

/// Centralized validation logic used across all form controllers.
abstract final class AppValidators {
  /// Bangladesh mobile: 11 digits, starts with 013-019.
  /// Accepts optional +88 or 88 country prefix.
  static final RegExp _bdPhone = RegExp(r'^(?:\+88|88)?01[3-9]\d{8}$');

  static String? validateBdPhone(String? value) {
    final String trimmed = (value ?? '').trim().replaceAll(' ', '');
    if (trimmed.isEmpty) {
      return 'err_phone_empty'.tr;
    }
    if (!_bdPhone.hasMatch(trimmed)) {
      return 'err_phone_invalid'.tr;
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if ((value ?? '').isEmpty) {
      return 'err_password_empty'.tr;
    }
    if ((value ?? '').length < 8) {
      return 'err_password_short'.tr;
    }
    return null;
  }

  static String? validateNewPassword(String? value) {
    final String text = value ?? '';
    if (text.length < 8 || !RegExp(r'\d').hasMatch(text)) {
      return 'err_new_password'.tr;
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String newPassword) {
    if ((value ?? '').isEmpty) {
      return 'err_confirm_password'.tr;
    }
    if (value != newPassword) {
      return 'err_passwords_mismatch'.tr;
    }
    return null;
  }

  static String? validateRequired(String? value, String label) {
    if ((value ?? '').trim().isEmpty) {
      if (label == 'full name') {
        return 'err_required_name'.tr;
      }
      return 'Please enter your $label';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final String trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'err_email_empty'.tr;
    }
    final bool valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed);
    if (!valid) {
      return 'err_email_invalid'.tr;
    }
    return null;
  }
}
