import 'package:bd_address_picker/bd_address_picker.dart';

Map<String, String> _buildLocationTranslations() {
  final locations = <String, String>{};

  for (final division in BdAddressService.getDivisions()) {
    locations[division.nameEn] = division.nameBn;
    for (final district in BdAddressService.getDistrictsByDivision(
      division.id,
    )) {
      locations[district.nameEn] = district.nameBn;
      for (final upazila in BdAddressService.getUpazilasByDistrict(
        district.id,
      )) {
        locations[upazila.nameEn] = upazila.nameBn;
      }
    }
  }

  locations.addAll(_additionalLocationTranslations);
  return Map.unmodifiable(locations);
}

const Map<String, String> _additionalLocationTranslations = {
  'A.K. Khan Gate': 'এ কে খান গেট',
  'AK Khan Gate': 'এ কে খান গেট',
  'Barisal': 'বরিশাল',
  'Bogra': 'বগুড়া',
  'Bridge': 'ব্রিজ',
  'Bus Stand': 'বাস স্ট্যান্ড',
  'Bus Stop': 'বাস স্টপ',
  'Bus Terminal': 'বাস টার্মিনাল',
  'Chittagong': 'চট্টগ্রাম',
  'Circle': 'সার্কেল',
  'Comilla': 'কুমিল্লা',
  'Dampara': 'দামপাড়া',
  'Dolphin': 'ডলফিন',
  'Dolphin Mor': 'ডলফিন মোড়',
  'Gabtoli': 'গাবতলী',
  'Gate': 'গেট',
  'Humayun Rashid Chattar': 'হুমায়ুন রশীদ চত্বর',
  'Humayun Rashid Chattar, Sylhet': 'হুমায়ুন রশীদ চত্বর, সিলেট',
  'Junction': 'জংশন',
  'Jessore': 'যশোর',
  'Jhalokathi': 'ঝালকাঠি',
  'Kalatoli': 'কলাতলী',
  'Kolatoli': 'কলাতলী',
  'Maulvibazar': 'মৌলভীবাজার',
  'Market': 'মার্কেট',
  'Mor': 'মোড়',
  'New': 'নিউ',
  'Place': 'প্লেস',
  'Road': 'রোড',
  'Sayedabad': 'সায়েদাবাদ',
  'Sayadabad': 'সায়েদাবাদ',
  'Terminal': 'টার্মিনাল',
};

final Map<String, String> bnBdLocationNames = _buildLocationTranslations();
