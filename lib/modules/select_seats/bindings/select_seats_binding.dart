import 'package:get/get.dart';

import '../controllers/select_seats_controller.dart';

/// Dependency binding for the select seats module.
class SelectSeatsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SelectSeatsController>(SelectSeatsController.new);
  }
}
