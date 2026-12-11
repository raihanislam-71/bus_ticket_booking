import 'package:bd_address_picker/bd_address_picker.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/app_navigation.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/travel_date_helper.dart';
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
  final TextEditingController fromCityTextController = TextEditingController();
  final TextEditingController toCityTextController = TextEditingController();

  String get formattedDate => travelDate == null
      ? ''
      : TravelDateHelper.formatDisplayDate(travelDate!);

  String get formattedReturnDate => returnDate == null
      ? ''
      : TravelDateHelper.formatDisplayDate(returnDate!);

  String get selectedStorageDate =>
      TravelDateHelper.formatStorageDate(travelDate ?? DateTime.now());

  @override
  void onClose() {
    fromCityTextController.dispose();
    toCityTextController.dispose();
    super.onClose();
  }

  void _clearResults() {
    hasSearched = false;
    matchingBuses = [];
  }

  List<BusModel> _computeMatchingBuses() {
    final targetDate = travelDate;
    if (targetDate == null) return [];
    final homeBuses = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>().allBuses
        : <BusModel>[];

    final now = DateTime.now();
    return homeBuses.where((bus) {
      final matchesRoute =
          BdAddressService.matchesQuery(bus.route, '', fromCity) &&
          BdAddressService.matchesQuery(bus.route, '', toCity);
      final notDeparted = !TravelDateHelper.isDeparturePassed(
        date: targetDate,
        departureTime: bus.departs,
        now: now,
      );
      return matchesRoute &&
          notDeparted &&
          bus.runsOnDate(targetDate, now: now);
    }).toList();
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
    fromCityTextController.text = fromCity;
    toCityTextController.text = toCity;
    _clearResults();
    update();
  }

  void setFromCity(String city) {
    fromCity = city;
    if (fromCityTextController.text != city) {
      fromCityTextController.text = city;
    }
    _clearResults();
    update();
  }

  void setToCity(String city) {
    toCity = city;
    if (toCityTextController.text != city) {
      toCityTextController.text = city;
    }
    _clearResults();
    update();
  }

  Future<void> pickTravelDate(BuildContext context) async {
    final today = TravelDateHelper.dateOnly(DateTime.now());
    final maxDate = today.add(
      const Duration(days: TravelDateHelper.maxAdvanceBookingDays),
    );
    var initial = travelDate ?? today;
    if (initial.isBefore(today)) initial = today;
    if (initial.isAfter(maxDate)) initial = maxDate;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: maxDate,
    );
    if (picked != null) {
      travelDate = picked;
      if (returnDate != null && returnDate!.isBefore(picked)) {
        returnDate = picked.isBefore(maxDate)
            ? picked.add(const Duration(days: 1))
            : maxDate;
      }
      _clearResults();
      update();
    }
  }

  Future<void> pickReturnDate(BuildContext context) async {
    final today = TravelDateHelper.dateOnly(DateTime.now());
    final maxDate = today.add(
      const Duration(days: TravelDateHelper.maxAdvanceBookingDays),
    );
    final minDate = (travelDate != null && !travelDate!.isBefore(today))
        ? travelDate!
        : today;
    var initial =
        (returnDate == null || returnDate!.isBefore(minDate))
            ? minDate
            : returnDate!;
    if (initial.isAfter(maxDate)) initial = maxDate;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: minDate,
      lastDate: maxDate,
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
    if (!TravelDateHelper.isWithinBookingWindow(travelDate!) ||
        (isRoundTrip && !TravelDateHelper.isWithinBookingWindow(returnDate!))) {
      AppSnackbar.error('error'.tr, 'booking_window_error'.tr);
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
