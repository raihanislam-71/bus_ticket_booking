import 'package:get/get.dart';

import '../controllers/search_buses_controller.dart';

/// Dependency binding for the search buses module.
class SearchBusesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SearchBusesController>(SearchBusesController.new);
  }
}
