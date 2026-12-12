import 'dart:ui' show Locale;

import 'package:bus_ticket_booking/core/localization/app_translator.dart';
import 'package:bus_ticket_booking/core/services/location_translation_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel(LocationTranslationService.channelName);

  setUp(() {
    Get.locale = const Locale('bn', 'BD');
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    debugDefaultTargetPlatformOverride = null;
    Get.locale = const Locale('en', 'US');
  });

  test(
    'uses the Android Google translation channel for Bangla locations',
    () async {
      MethodCall? receivedCall;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            receivedCall = call;
            return 'সায়েদাবাদ';
          });

      final result = await LocationTranslationService.translate(
        'Mystery Harbor',
      );

      expect(receivedCall?.method, 'translateLocation');
      expect(receivedCall?.arguments, {'text': 'Mystery Harbor'});
      expect(result.text, 'সায়েদাবাদ');
      expect(result.translatedByGoogle, isTrue);
      expect(result.unavailable, isFalse);
    },
  );

  test('uses the offline fallback and reports channel errors', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          throw PlatformException(code: 'MODEL_DOWNLOAD_FAILED');
        });

    final result = await LocationTranslationService.translate('Unknown Harbor');

    expect(result.text, AppTranslator.location('Unknown Harbor'));
    expect(result.translatedByGoogle, isFalse);
    expect(result.unavailable, isTrue);
  });

  test('keeps the existing fallback on non-Android platforms', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;

    final result = await LocationTranslationService.translate('Sayedabad');

    expect(result.text, 'সায়েদাবাদ');
    expect(result.translatedByGoogle, isFalse);
    expect(result.unavailable, isFalse);
  });
}
