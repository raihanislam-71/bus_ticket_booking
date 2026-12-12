import 'dart:ui' show Locale;

import 'package:bus_ticket_booking/core/localization/app_translator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  setUp(() => Get.locale = const Locale('bn', 'BD'));
  tearDown(() => Get.locale = const Locale('en', 'US'));

  test(
    'translates known admin locations and transliterates new place names',
    () {
      expect(
        AppTranslator.location('AK Khan Gate, Chattogram'),
        'এ কে খান গেট, চট্টগ্রাম',
      );
      expect(
        AppTranslator.location('Sayedabad Bus Terminal, Dhaka'),
        'সায়েদাবাদ বাস টার্মিনাল, ঢাকা',
      );
      expect(
        AppTranslator.location("Kalatoli Dolphin Mor, Cox's Bazar"),
        'কলাতলী ডলফিন মোড়, কক্সবাজার',
      );
      expect(AppTranslator.location('New Place'), 'নিউ প্লেস');
      expect(
        AppTranslator.location('Brahmanbaria → Dhaka'),
        'ব্রাহ্মণবাড়িয়া → ঢাকা',
      );
      expect(
        AppTranslator.location('Dhaka - Gabtoli Bus Terminal'),
        'ঢাকা - গাবতলী বাস টার্মিনাল',
      );
      expect(AppTranslator.text('USB Charging'), 'ইউএসবি চার্জিং');
      expect(
        AppTranslator.location('Humayun Rashid Chattar, Sylhet'),
        'হুমায়ুন রশীদ চত্বর, সিলেট',
      );

      final unknownLocation = AppTranslator.location('Unknown Harbor');
      expect(RegExp(r'[A-Za-z]').hasMatch(unknownLocation), isFalse);
    },
  );

  test('corrects Google Brahmanbaria transliteration', () {
    expect(
      AppTranslator.correctLocationTranslation(
        'Brahmanbaria → Dhaka',
        'ব্রাহ্মণবারিয়া → ঢাকা',
      ),
      'ব্রাহ্মণবাড়িয়া → ঢাকা',
    );
  });

  test('leaves ordinary user text on the existing translator path', () {
    const review = 'New Place is a nice location';
    expect(AppTranslator.text(review), review);
  });

  test('does not convert place names while the app is in English', () {
    Get.locale = const Locale('en', 'US');
    expect(AppTranslator.location('New Place'), 'New Place');
  });
}
