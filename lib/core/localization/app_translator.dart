import 'package:get/get.dart';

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
}
