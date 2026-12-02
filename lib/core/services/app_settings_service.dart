// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists theme mode, language locale, and user profile locally.
class AppSettingsService {
  static const String _themeKey = 'app_theme_mode';
  static const String _localeKey = 'app_locale_code';
  static const String _userNameKey = 'profile_user_name';
  static const String _userPhoneKey = 'profile_user_phone';
  static const String _userPhotoKey = 'profile_user_photo';

  static const String defaultName = 'Raihan Islam';
  static const String defaultPhone = '+880 1721693176';

  Future<ThemeMode> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_themeKey);
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await prefs.setString(_themeKey, value);
  }

  Future<Locale> getLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_localeKey);
    if (code == 'bn_BD') {
      return const Locale('bn', 'BD');
    }
    return const Locale('en', 'US');
  }

  Future<void> saveLocale(Locale locale) async {
    final prefs = await SharedPreferences.getInstance();
    final code = '${locale.languageCode}_${locale.countryCode ?? 'US'}';
    await prefs.setString(_localeKey, code);
  }

  Future<({String name, String phone, String? photoPath})>
      getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_userNameKey) ?? defaultName;
    final phone = prefs.getString(_userPhoneKey) ?? defaultPhone;
    final photoPath = prefs.getString(_userPhotoKey);
    return (name: name, phone: phone, photoPath: photoPath);
  }

  Future<void> saveUserProfile({
    required String name,
    required String phone,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userNameKey, name.trim());
    await prefs.setString(_userPhoneKey, phone.trim());
  }

  Future<void> saveUserPhoto(String photoPath) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userPhotoKey, photoPath);
  }
}
