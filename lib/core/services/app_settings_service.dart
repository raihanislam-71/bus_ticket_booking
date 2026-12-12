// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'secure_storage_service.dart';

/// Persists theme mode, language locale, and encrypted user profile locally.
class AppSettingsService {
  AppSettingsService({SecureStorageService? secureStorage})
      : _secure = secureStorage ??
            (Get.isRegistered<SecureStorageService>()
                ? Get.find<SecureStorageService>()
                : SecureStorageService());

  final SecureStorageService _secure;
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
    final prefs = await SharedPreferences.getInstance();
    final userLocale = uid == null || uid.isEmpty
        ? null
        : prefs.getString('${_localeKey}_$uid');
    return parseLocale(userLocale ?? prefs.getString(_localeKey));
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
    final prefs = await SharedPreferences.getInstance();
    final localeCode = localeToString(locale);
    await prefs.setString(_localeKey, localeCode);
    if (uid != null && uid.isNotEmpty) {
      await prefs.setString('${_localeKey}_$uid', localeCode);
    }
  }

  Future<({String name, String phone, String? photoPath})>
      getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final name = await _secure.readOrMigrate(
          key: _userNameKey,
          legacyRead: () async => prefs.getString(_userNameKey),
          legacyDelete: () => prefs.remove(_userNameKey),
        ) ??
        defaultName;
    final phone = await _secure.readOrMigrate(
          key: _userPhoneKey,
          legacyRead: () async => prefs.getString(_userPhoneKey),
          legacyDelete: () => prefs.remove(_userPhoneKey),
        ) ??
        defaultPhone;
    final photoPath = await _secure.readOrMigrate(
      key: _userPhotoKey,
      legacyRead: () async => prefs.getString(_userPhotoKey),
      legacyDelete: () => prefs.remove(_userPhotoKey),
    );
    return (name: name, phone: phone, photoPath: photoPath);
  }

  Future<void> saveUserProfile({
    required String name,
    required String phone,
  }) async {
    await _secure.write(_userNameKey, name.trim());
    await _secure.write(_userPhoneKey, phone.trim());
  }

  Future<void> saveUserPhoto(String? photoPath) async {
    if (photoPath == null || photoPath.trim().isEmpty) {
      await _secure.delete(_userPhotoKey);
      return;
    }
    await _secure.write(_userPhotoKey, photoPath.trim());
  }

  Future<void> clearUserProfile() async {
    await _secure.delete(_userNameKey);
    await _secure.delete(_userPhoneKey);
    await _secure.delete(_userPhotoKey);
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
