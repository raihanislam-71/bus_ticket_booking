import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/app_translator.dart';
import '../../../core/utils/app_navigation.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../home/controllers/home_controller.dart';
import '../../home/models/bus_model.dart';

/// Controller managing trip type, route selection, travel dates, and results.
class SearchBusesController extends GetxController {
  bool isRoundTrip = false;
  String fromCity = '';
  String toCity = '';
  DateTime? travelDate;
  DateTime? returnDate;
  bool hasSearched = false;
  List<BusModel> matchingBuses = [];

  final List<String> cities = const [
    'Dhaka',
    'Chittagong',
    'Cox\'s Bazar',
    'Sylhet',
    'Rajshahi',
    'Khulna',
    'Cumilla',
  ];

  static const List<String> _weekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  static const List<String> _bnWeekdays = [
    'সোম',
    'মঙ্গল',
    'বুধ',
    'বৃহঃ',
    'শুক্র',
    'শনি',
    'রবি',
  ];
  static const List<String> _bnMonths = [
    'জানু',
    'ফেব্রু',
    'মার্চ',
    'এপ্রিল',
    'মে',
    'জুন',
    'জুলাই',
    'আগস্ট',
    'সেপ্টে',
    'অক্টো',
    'নভে',
    'ডিসে',
  ];

  String get formattedDate =>
      travelDate == null ? '' : _formatDate(travelDate!);

  String get formattedReturnDate =>
      returnDate == null ? '' : _formatDate(returnDate!);

  String _formatDate(DateTime date) {
    final weekdays = AppTranslator.isBangla ? _bnWeekdays : _weekdays;
    final months = AppTranslator.isBangla ? _bnMonths : _months;
    final dayName = weekdays[date.weekday - 1];
    final monthName = months[date.month - 1];
    return '$dayName, ${date.day} $monthName ${date.year}';
  }

  void _clearResults() {
    hasSearched = false;
    matchingBuses = [];
  }

  List<BusModel> _computeMatchingBuses() {
    final homeBuses = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>().allBuses
        : <BusModel>[];

    final routeMatches = homeBuses
        .where(
          (bus) =>
              bus.route.toLowerCase().contains(fromCity.toLowerCase()) &&
              bus.route.toLowerCase().contains(toCity.toLowerCase()),
        )
        .toList();

    return routeMatches.isNotEmpty ? routeMatches : homeBuses;
  }

  void setTripType(bool roundTrip) {
    if (isRoundTrip == roundTrip) return;
    isRoundTrip = roundTrip;
    _clearResults();
    update();
  }

  void swapCities() {
    if (fromCity.isEmpty && toCity.isEmpty) return;
    final temp = fromCity;
    fromCity = toCity;
    toCity = temp;
    _clearResults();
    update();
  }

  void setFromCity(String city) {
    fromCity = city;
    _clearResults();
    update();
  }

  void setToCity(String city) {
    toCity = city;
    _clearResults();
    update();
  }

  Future<void> pickTravelDate(BuildContext context) async {
    final DateTime initial = travelDate ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      travelDate = picked;
      if (returnDate != null && returnDate!.isBefore(picked)) {
        returnDate = picked.add(const Duration(days: 1));
      }
      _clearResults();
      update();
    }
  }

  Future<void> pickReturnDate(BuildContext context) async {
    final DateTime minDate = travelDate ?? DateTime.now();
    final DateTime initial =
        (returnDate == null || returnDate!.isBefore(minDate))
            ? minDate
            : returnDate!;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: minDate,
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      returnDate = picked;
      _clearResults();
      update();
    }
  }

  void searchBuses() {
    if (fromCity.isEmpty ||
        toCity.isEmpty ||
        travelDate == null ||
        (isRoundTrip && returnDate == null)) {
      AppSnackbar.error('error'.tr, 'fill_search_fields'.tr);
      return;
    }
    if (fromCity == toCity) {
      AppSnackbar.error('error'.tr, 'same_city_error'.tr);
      return;
    }
    hasSearched = true;
    matchingBuses = _computeMatchingBuses();
    update();
  }

  void onBottomNavTap(int index) {
    if (index == 0) {
      AppNavigation.backToHome();
    }
    if (index == 2) {
      Get.toNamed('/bookings');
    } else if (index == 3) {
      Get.toNamed('/profile');
    }
  }
}
