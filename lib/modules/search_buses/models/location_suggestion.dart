import 'package:bd_address_picker/bd_address_picker.dart';

import '../../../core/localization/app_translator.dart';

class LocationSuggestion {
  const LocationSuggestion({
    required this.name,
    required this.searchName,
    required this.parentPath,
    required this.value,
    required this.level,
  });

  final String name;
  final String searchName;
  final String parentPath;
  final String value;
  final int level;

  factory LocationSuggestion.fromResult(BdAddressSearchResult result) {
    final parentNames = <String>[];
    final language = AppTranslator.isBangla
        ? BdLanguage.bangla
        : BdLanguage.english;
    final district = result.district;
    final upazila = result.upazila;
    if (upazila != null && district != null) {
      parentNames.add(district.displayName(language));
    }
    if (district != null) {
      parentNames.add(result.division.displayName(language));
    }

    final name =
        upazila?.displayName(language) ??
        district?.displayName(language) ??
        result.division.displayName(language);
    final searchName =
        upazila?.nameEn ?? district?.nameEn ?? result.division.nameEn;

    return LocationSuggestion(
      name: name,
      searchName: searchName,
      parentPath: parentNames.join(', '),
      value: searchName,
      level: upazila != null
          ? 2
          : district != null
          ? 1
          : 0,
    );
  }

  static List<LocationSuggestion> search(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];

    final suggestions = BdAddressService.search(trimmed, limit: 2500)
        .where((result) => result.postalCode == null)
        .map(LocationSuggestion.fromResult)
        .toList();
    final normalizedQuery = trimmed.toLowerCase();
    suggestions.sort((left, right) {
      final rank = _matchRank(
        left.searchName,
        normalizedQuery,
      ).compareTo(_matchRank(right.searchName, normalizedQuery));
      if (rank != 0) return rank;
      final level = left.level.compareTo(right.level);
      if (level != 0) return level;
      return left.searchName.compareTo(right.searchName);
    });
    return suggestions.take(8).toList(growable: false);
  }

  static int _matchRank(String name, String query) {
    final normalizedName = name.toLowerCase();
    if (normalizedName == query) return 0;
    if (normalizedName.startsWith(query)) return 1;
    return 2;
  }
}
