/// Centralized validation logic used across all form controllers.
abstract final class AppValidators {
  /// Bangladesh mobile: 11 digits, starts with 013-019.
  /// Accepts optional +88 or 88 country prefix.
  static final RegExp _bdPhone = RegExp(r'^(?:\+88|88)?01[3-9]\d{8}$');

  static String? validateBdPhone(String? value) {
    final String trimmed = (value ?? '').trim().replaceAll(' ', '');
    if (trimmed.isEmpty) {
      return 'Please enter your phone number';
    }
    if (!_bdPhone.hasMatch(trimmed)) {
      return 'Enter a valid BD number (e.g. 017XXXXXXXX)';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if ((value ?? '').isEmpty) {
      return 'Please enter your password';
    }
    if ((value ?? '').length < 8) {
      return 'Password must be at least 8 characters';
    }
    return null;
  }

  static String? validateNewPassword(String? value) {
    final String text = value ?? '';
    if (text.length < 8 || !RegExp(r'\d').hasMatch(text)) {
      return 'Use at least 8 characters, including a number';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String newPassword) {
    if ((value ?? '').isEmpty) {
      return 'Please confirm your password';
    }
    if (value != newPassword) {
      return 'Passwords do not match';
    }
    return null;
  }

  static String? validateRequired(String? value, String label) {
    if ((value ?? '').trim().isEmpty) {
      return 'Please enter your $label';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final String trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Please enter your email address';
    }
    final bool valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed);
    if (!valid) {
      return 'Enter a valid email address';
    }
    return null;
  }
}
