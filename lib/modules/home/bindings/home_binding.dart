import 'package:get/get.dart';

import '../controllers/home_controller.dart';

/// Dependency binding for the home module.
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(HomeController.new);
  }
}
