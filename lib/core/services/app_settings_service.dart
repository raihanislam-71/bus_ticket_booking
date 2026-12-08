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

  Future<ThemeMode> getThemeMode({String? uid}) async {
    if (uid == null || uid.isEmpty) return ThemeMode.system;
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString('${_themeKey}_$uid');
    return parseThemeMode(value);
  }

  static ThemeMode parseThemeMode(String? value) {
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  static String themeModeToString(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
  }

  Future<void> saveThemeMode(ThemeMode mode, {String? uid}) async {
    if (uid == null || uid.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('${_themeKey}_$uid', themeModeToString(mode));
  }

  Future<Locale> getLocale({String? uid}) async {
    if (uid == null || uid.isEmpty) return const Locale('en', 'US');
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString('${_localeKey}_$uid');
    return parseLocale(code);
  }

  static Locale parseLocale(String? code) {
    if (code == 'bn_BD') {
      return const Locale('bn', 'BD');
    }
    return const Locale('en', 'US');
  }

  static String localeToString(Locale locale) {
    return '${locale.languageCode}_${locale.countryCode ?? 'US'}';
  }

  Future<void> saveLocale(Locale locale, {String? uid}) async {
    if (uid == null || uid.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('${_localeKey}_$uid', localeToString(locale));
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

  Future<void> saveUserPhoto(String? photoPath) async {
    final prefs = await SharedPreferences.getInstance();
    if (photoPath == null || photoPath.trim().isEmpty) {
      await prefs.remove(_userPhotoKey);
      return;
    }
    await prefs.setString(_userPhotoKey, photoPath.trim());
  }

  Future<void> clearUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userNameKey);
    await prefs.remove(_userPhoneKey);
    await prefs.remove(_userPhotoKey);
  }

  Future<void> clearUserPreferences(String uid) async {
    if (uid.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('${_themeKey}_$uid');
    await prefs.remove('${_localeKey}_$uid');
  }
}
