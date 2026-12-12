import 'package:get/get.dart';
import 'package:scriptly/scriptly.dart';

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

  static const Map<String, String> _locationOverrides = {
    'AK Khan Gate': 'এ কে খান গেট',
    'A.K. Khan Gate': 'এ কে খান গেট',
    'Brahmanbaria': 'ব্রাহ্মণবাড়িয়া',
    'Sayedabad': 'সায়েদাবাদ',
    'Sayadabad': 'সায়েদাবাদ',
    'Kalatoli': 'কলাতলী',
    'Kolatoli': 'কলাতলী',
    'Dolphin Mor': 'ডলফিন মোড়',
    'Dolphin': 'ডলফিন',
    'Mor': 'মোড়',
    'Gate': 'গেট',
    'Bus Terminal': 'বাস টার্মিনাল',
    'Bus Stand': 'বাস স্ট্যান্ড',
    'Bus Stop': 'বাস স্টপ',
    'New': 'নিউ',
    'Place': 'প্লেস',
    'Terminal': 'টার্মিনাল',
    'Road': 'রোড',
    'Bridge': 'ব্রিজ',
    'Market': 'মার্কেট',
    'Circle': 'সার্কেল',
    'Junction': 'জংশন',
  };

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
    return Scriptly.convert(
      text(input),
      from: LanguageScript.latin,
      to: LanguageScript.bengali,
      options: const ConversionOptions(customDictionary: _locationOverrides),
    ).text;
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
