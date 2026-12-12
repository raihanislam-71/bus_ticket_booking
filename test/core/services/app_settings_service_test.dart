import 'dart:ui' show Locale;

import 'package:bus_ticket_booking/core/services/app_settings_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('uses the saved app locale when no user is signed in', () async {
    final settings = AppSettingsService();

    await settings.saveLocale(const Locale('bn', 'BD'), uid: 'user-1');

    expect(await settings.getLocale(), const Locale('bn', 'BD'));
    expect(await settings.getLocale(uid: 'user-1'), const Locale('bn', 'BD'));
  });

  test('keeps the app locale after clearing user-specific settings', () async {
    final settings = AppSettingsService();
    await settings.saveLocale(const Locale('bn', 'BD'), uid: 'user-1');

    await settings.clearUserPreferences('user-1');

    expect(await settings.getLocale(), const Locale('bn', 'BD'));
    expect(await settings.getLocale(uid: 'user-1'), const Locale('bn', 'BD'));
  });

  test('uses an account locale before the app-wide locale', () async {
    final settings = AppSettingsService();
    await settings.saveLocale(const Locale('bn', 'BD'), uid: 'user-1');
    await settings.saveLocale(const Locale('en', 'US'));

    expect(await settings.getLocale(uid: 'user-1'), const Locale('bn', 'BD'));
    expect(await settings.getLocale(), const Locale('en', 'US'));
  });
}
