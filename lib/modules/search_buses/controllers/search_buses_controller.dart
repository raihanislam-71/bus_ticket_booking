import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/app_navigation.dart';
import '../../home/controllers/home_controller.dart';
import '../../home/models/bus_model.dart';

/// Controller managing trip type, route selection, travel date, and results.
class SearchBusesController extends GetxController {
  bool isRoundTrip = false;
  String fromCity = 'Dhaka';
  String toCity = 'Chittagong';
  DateTime travelDate = DateTime(2025, 11, 29);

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

  String get formattedDate {
    final dayName = _weekdays[travelDate.weekday - 1];
    final monthName = _months[travelDate.month - 1];
    return '$dayName, ${travelDate.day} $monthName ${travelDate.year}';
  }

  List<BusModel> get matchingBuses {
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
    update();
  }

  void swapCities() {
    final temp = fromCity;
    fromCity = toCity;
    toCity = temp;
    update();
  }

  void setFromCity(String city) {
    fromCity = city;
    update();
  }

  void setToCity(String city) {
    toCity = city;
    update();
  }

  Future<void> pickTravelDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: travelDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      travelDate = picked;
      update();
    }
  }

  void searchBuses() {
    update();
  }

  void onBottomNavTap(int index) {
    if (index == 0) {
      AppNavigation.backToHome();
    }
    if (index == 2) {
      Get.toNamed('/bookings');
    }
  }
}
