import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/app_translator.dart';
import '../../../core/services/firestore_service.dart';
import '../../bookings/controllers/bookings_controller.dart';
import '../models/bus_fallback_data.dart';
import '../models/bus_model.dart';

/// Controller managing home screen state, search, and categorized bus lists.
class HomeController extends GetxController {
  late TextEditingController searchController;

  int selectedNavIndex = 0;
  String searchQuery = '';
  List<BusModel> allBuses = List<BusModel>.of(BusFallbackData.buses);

  @override
  void onInit() {
    super.onInit();
    searchController = TextEditingController();
    loadBuses();
  }

  Future<void> loadBuses() async {
    try {
      final remote = await Get.find<FirestoreService>().fetchActiveBuses();
      if (remote.isNotEmpty) {
        allBuses = remote;
        update();
      }
    } on Exception {
      // Keep fallback buses if Firestore is empty or offline.
    }
  }

  List<BusModel> get visibleBuses => _filterByQuery(allBuses);

  List<BusModel> busesByCategory(String category) {
    final categoryBuses = allBuses.where((bus) => bus.category == category);
    return _filterByQuery(categoryBuses);
  }

  List<BusModel> _filterByQuery(Iterable<BusModel> buses) {
    if (searchQuery.isEmpty) return buses.toList();
    final query = searchQuery.toLowerCase();
    return buses.where((bus) {
      final candidates = [
        bus.name,
        AppTranslator.text(bus.name),
        bus.route,
        AppTranslator.text(bus.route),
        bus.category,
        AppTranslator.text(bus.category),
      ];
      return candidates.any((text) => text.toLowerCase().contains(query));
    }).toList();
  }

  void onSearchChanged(String value) {
    searchQuery = value.trim();
    update();
  }

  void selectNavTab(int index) {
    if (index == 2 && Get.isRegistered<BookingsController>()) {
      Get.find<BookingsController>().loadTickets();
    }
    if (selectedNavIndex == index) return;
    selectedNavIndex = index;
    update();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
