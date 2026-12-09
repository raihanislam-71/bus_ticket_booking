import 'dart:async';

import 'package:get/get.dart';

import '../../home/controllers/home_controller.dart';
import '../../home/models/bus_model.dart';

/// Controller managing category filtering on the Available Buses screen.
class AvailableBusesController extends GetxController {
  final List<String> categories = const ['All', 'AC', 'AC Sleeper', 'Non AC'];
  String selectedCategory = 'AC';
  Timer? _clockTimer;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments is String && categories.contains(Get.arguments)) {
      selectedCategory = Get.arguments as String;
    }
    _clockTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => update(),
    );
  }

  List<BusModel> get filteredBuses {
    final now = DateTime.now();
    final all = (Get.isRegistered<HomeController>()
            ? Get.find<HomeController>().allBuses
            : <BusModel>[])
        .where((bus) => bus.nextTripDate(now: now) != null)
        .toList();
    if (selectedCategory == 'All') return all;
    return all.where((bus) => bus.category == selectedCategory).toList();
  }

  void selectCategory(String category) {
    if (selectedCategory == category) return;
    selectedCategory = category;
    update();
  }

  @override
  void onClose() {
    _clockTimer?.cancel();
    super.onClose();
  }
}
