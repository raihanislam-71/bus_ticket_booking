import 'dart:async';

import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/firestore_service.dart';
import '../models/counter_support_model.dart';

/// Controller for Help & Support counter list and live auto-search suggestions.
class HelpSupportController extends GetxController {
  final TextEditingController searchController = TextEditingController();

  List<CounterSupportModel> allCounters = [];
  String searchQuery = '';
  bool showSuggestions = false;
  bool isLoading = true;

  StreamSubscription<List<CounterSupportModel>>? _countersSub;

  @override
  void onInit() {
    super.onInit();
    _listenToCounterSupports();
  }

  void _listenToCounterSupports() {
    if (!Get.isRegistered<FirestoreService>()) {
      isLoading = false;
      return;
    }
    _countersSub = Get.find<FirestoreService>()
        .watchActiveCounterSupports()
        .listen(
          (counters) {
            allCounters = counters;
            isLoading = false;
            update();
          },
          onError: (_) {
            isLoading = false;
            update();
          },
        );
  }

  List<CounterSupportModel> get filteredCounters {
    final q = searchQuery.trim().toLowerCase();
    if (q.isEmpty) return allCounters;
    return allCounters.where((c) {
      return c.counterName.toLowerCase().contains(q) ||
          c.supportName.toLowerCase().contains(q) ||
          c.phoneNumber.toLowerCase().contains(q) ||
          c.email.toLowerCase().contains(q);
    }).toList();
  }

  List<CounterSupportModel> get suggestions {
    final q = searchQuery.trim().toLowerCase();
    if (q.isEmpty || !showSuggestions) return const [];
    return allCounters
        .where(
          (c) =>
              c.counterName.toLowerCase().contains(q) ||
              c.supportName.toLowerCase().contains(q),
        )
        .take(5)
        .toList();
  }

  void onSearchChanged(String value) {
    searchQuery = value;
    showSuggestions = value.trim().isNotEmpty;
    update();
  }

  void selectSuggestion(CounterSupportModel counter) {
    searchController.text = counter.counterName;
    searchController.selection = TextSelection.collapsed(
      offset: counter.counterName.length,
    );
    searchQuery = counter.counterName;
    showSuggestions = false;
    update();
  }

  void clearSearch() {
    searchController.clear();
    searchQuery = '';
    showSuggestions = false;
    update();
  }

  @override
  void onClose() {
    _countersSub?.cancel();
    searchController.dispose();
    super.onClose();
  }
}
