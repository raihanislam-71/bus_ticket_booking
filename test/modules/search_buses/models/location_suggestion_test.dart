import 'dart:ui' show Locale;

import 'package:bus_ticket_booking/modules/search_buses/models/location_suggestion.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  tearDown(() => Get.locale = const Locale('en', 'US'));

  test('shows Bangla address suggestions in Bangla locale', () {
    Get.locale = const Locale('bn', 'BD');

    final suggestions = LocationSuggestion.search('Brahmanbaria');

    expect(suggestions.first.name, 'ব্রাহ্মণবাড়িয়া');
    expect(suggestions.first.parentPath, 'চট্টগ্রাম');
  });

  test('keeps address suggestions in English in English locale', () {
    Get.locale = const Locale('en', 'US');

    final suggestions = LocationSuggestion.search('Brahmanbaria');

    expect(suggestions.first.name, 'Brahmanbaria');
    expect(suggestions.first.parentPath, 'Chattogram');
  });
}
