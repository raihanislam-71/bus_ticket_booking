import 'package:get/get.dart';

import '../controllers/available_buses_controller.dart';

/// Dependency binding for the available buses module.
class AvailableBusesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AvailableBusesController>(AvailableBusesController.new);
  }
}
