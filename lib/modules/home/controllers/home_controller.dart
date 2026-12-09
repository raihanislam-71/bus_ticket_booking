import 'dart:async';

import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/app_translator.dart';
import '../../../core/services/firestore_service.dart';
import '../../bookings/controllers/bookings_controller.dart';
import '../models/bus_model.dart';

/// Controller managing home screen state, search, and live Firestore buses.
class HomeController extends GetxController {
  late TextEditingController searchController;

  int selectedNavIndex = 0;
  String searchQuery = '';
  bool isLoading = true;
  List<BusModel> allBuses = [];
  StreamSubscription<List<BusModel>>? _busesSub;
  Timer? _clockTimer;

  @override
  void onInit() {
    super.onInit();
    searchController = TextEditingController();
    _listenToBuses();
    _clockTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => update(),
    );
  }

  void _listenToBuses() {
    if (!Get.isRegistered<FirestoreService>()) {
      isLoading = false;
      update();
      return;
    }
    _busesSub = Get.find<FirestoreService>().watchActiveBuses().listen(
      (remote) {
        allBuses = remote;
        isLoading = false;
        update();
      },
      onError: (_) {
        allBuses = [];
        isLoading = false;
        update();
      },
    );
  }

  Future<void> refreshBuses() async {
    if (!Get.isRegistered<FirestoreService>()) return;
    try {
      allBuses = await Get.find<FirestoreService>().fetchActiveBuses();
      update();
    } on Exception {
      // Keep existing list if refresh fails.
    }
  }

  List<BusModel> get _upcomingBuses {
    final now = DateTime.now();
    return allBuses.where((bus) => bus.nextTripDate(now: now) != null).toList();
  }

  List<BusModel> get visibleBuses => _filterByQuery(_upcomingBuses);

  List<BusModel> busesByCategory(String category) {
    final categoryBuses =
        _upcomingBuses.where((bus) => bus.category == category);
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
    _clockTimer?.cancel();
    _busesSub?.cancel();
    searchController.dispose();
    super.onClose();
  }
}
