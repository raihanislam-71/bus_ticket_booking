import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../localization/app_translator.dart';

class LocationTranslationResult {
  const LocationTranslationResult({
    required this.text,
    this.translatedByGoogle = false,
    this.unavailable = false,
  });

  final String text;
  final bool translatedByGoogle;
  final bool unavailable;
}

abstract final class LocationTranslationService {
  static const String channelName =
      'com.example.bus_ticket_booking/location_translation';
  static const MethodChannel _channel = MethodChannel(channelName);
  static const Duration _retryDelay = Duration(minutes: 1);
  static final Map<String, Future<LocationTranslationResult>> _cache = {};
  static final Map<String, DateTime> _retryAfter = {};

  static Future<LocationTranslationResult> translate(String input) {
    final fallback = AppTranslator.location(input);
    if (!AppTranslator.isBangla || input.trim().isEmpty) {
      return Future.value(LocationTranslationResult(text: input));
    }
    if (AppTranslator.containsKnownLocation(input) ||
        !RegExp(r'[A-Za-z]').hasMatch(input) ||
        kIsWeb ||
        defaultTargetPlatform != TargetPlatform.android) {
      return Future.value(LocationTranslationResult(text: fallback));
    }

    final retryAfter = _retryAfter[input];
    if (retryAfter != null && retryAfter.isAfter(DateTime.now())) {
      return Future.value(
        LocationTranslationResult(text: fallback, unavailable: true),
      );
    }
    final cached = _cache[input];
    if (cached != null) return cached;

    late final Future<LocationTranslationResult> request;
    request = _translateOnAndroid(input, fallback).then(
      (result) {
        if (!result.translatedByGoogle && identical(_cache[input], request)) {
          _cache.remove(input);
          _retryAfter[input] = DateTime.now().add(_retryDelay);
        }
        return result;
      },
      onError: (Object error, StackTrace stackTrace) {
        _cache.remove(input);
        _retryAfter[input] = DateTime.now().add(_retryDelay);
        debugPrint('Unexpected location translation error: $error');
        debugPrintStack(stackTrace: stackTrace);
        Error.throwWithStackTrace(error, stackTrace);
      },
    );
    _cache[input] = request;
    return request;
  }

  static Future<LocationTranslationResult> _translateOnAndroid(
    String input,
    String fallback,
  ) async {
    try {
      final translated = await _channel.invokeMethod<String>(
        'translateLocation',
        {'text': input},
      );
      if (translated == null || translated.trim().isEmpty) {
        debugPrint('Google ML Kit returned an empty location translation.');
        return LocationTranslationResult(text: fallback, unavailable: true);
      }
      return LocationTranslationResult(
        text: AppTranslator.correctLocationTranslation(input, translated),
        translatedByGoogle: true,
      );
    } on PlatformException catch (error, stackTrace) {
      debugPrint(
        'Google ML Kit translation failed (${error.code}): ${error.message}',
      );
      debugPrintStack(stackTrace: stackTrace);
      return LocationTranslationResult(text: fallback, unavailable: true);
    } on MissingPluginException catch (error, stackTrace) {
      debugPrint('Android location translation channel is unavailable: $error');
      debugPrintStack(stackTrace: stackTrace);
      return LocationTranslationResult(text: fallback, unavailable: true);
    }
  }
}
