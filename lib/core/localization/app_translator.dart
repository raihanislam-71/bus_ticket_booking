import 'package:get/get.dart';
import 'package:scriptly/scriptly.dart';

import 'bn_bd_location_names.dart';

/// Translates structured app entities (bus names, cities, categories, features)
/// into Bangla when the active locale is Bangla (`bn`).
abstract final class AppTranslator {
  static bool get isBangla => Get.locale?.languageCode == 'bn';

  static const Map<String, String> _wordMap = {
    'Dhaka': 'ঢাকা',
    'Chittagong': 'চট্টগ্রাম',
    'Chattogram': 'চট্টগ্রাম',
    "Cox's Bazar": 'কক্সবাজার',
    'Sylhet': 'সিলেট',
    'Rajshahi': 'রাজশাহী',
    'Khulna': 'খুলনা',
    'Cumilla': 'কুমিল্লা',
    'Feni': 'ফেনী',
    'Gabtoli': 'গাবতলী',
    'Dampara': 'দামপাড়া',
    'Bus Terminal': 'বাস টার্মিনাল',
    'AC Sleeper': 'এসি স্লিপার',
    'USB Charging': 'ইউএসবি চার্জিং',
    'Non AC': 'নন এসি',
    'AC': 'এসি',
    'All': 'সব',
    'WiFi': 'ওয়াইফাই',
    'Comfortable': 'আরামদায়ক',
    'Rai Bus': 'রাই বাস',
    'Premier': 'প্রিমিয়ার',
    'Royal': 'রয়্যাল',
    'Executive': 'এক্সিকিউটিভ',
    'Classic': 'ক্লাসিক',
    'Express': 'এক্সপ্রেস',
    'Highway': 'হাইওয়ে',
    'Sleeper': 'স্লিপার',
    'Luxury': 'লাক্সারি',
    'Night Coach': 'নাইট কোচ',
    'ratings': 'রেটিং',
    'rating': 'রেটিং',
    'km': 'কিমি',
  };

  static final Map<String, String> _normalizedLocationNames = {
    for (final entry in bnBdLocationNames.entries)
      entry.key.toLowerCase(): entry.value,
  };

  static final RegExp _locationNamePattern = () {
    final entries = bnBdLocationNames.entries.toList()
      ..sort((left, right) => right.key.length.compareTo(left.key.length));
    final alternatives = entries.map((entry) => RegExp.escape(entry.key));
    return RegExp('\\b(?:${alternatives.join('|')})\\b', caseSensitive: false);
  }();

  /// Translates structured [input] to Bangla if active locale is `bn`.
  static String text(String input) {
    if (!isBangla || input.trim().isEmpty) return input;
    String result = input;
    _wordMap.forEach((en, bn) {
      result = result.replaceAll(
        RegExp('\\b${RegExp.escape(en)}\\b', caseSensitive: false),
        bn,
      );
    });
    return result;
  }

  /// Converts place names to Bangla without changing other user-provided text.
  static String location(String input) {
    if (!isBangla || input.trim().isEmpty) return input;

    final translated = StringBuffer();
    var offset = 0;
    for (final match in _locationNamePattern.allMatches(input)) {
      translated.write(_transliterate(input.substring(offset, match.start)));
      translated.write(
        _normalizedLocationNames[match.group(0)!.toLowerCase()] ??
            _transliterate(match.group(0)!),
      );
      offset = match.end;
    }

    translated.write(_transliterate(input.substring(offset)));
    return translated.toString();
  }

  static String _transliterate(String input) {
    if (!RegExp(r'[A-Za-z]').hasMatch(input)) return input;
    return Scriptly.convert(
      input,
      from: LanguageScript.latin,
      to: LanguageScript.bengali,
    ).text;
  }

  static bool containsKnownLocation(String input) {
    return _locationNamePattern.hasMatch(input);
  }

  static String correctLocationTranslation(String source, String translated) {
    if (!RegExp(
      r'\bBrahman\s*baria\b',
      caseSensitive: false,
    ).hasMatch(source)) {
      return translated;
    }
    return translated.replaceAll(
      RegExp(r'ব্রাহ্মণ\s*ব[^\s,→-]*'),
      'ব্রাহ্মণবাড়িয়া',
    );
  }
}
