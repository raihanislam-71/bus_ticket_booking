import 'package:get/get.dart';

import '../../modules/home/controllers/home_controller.dart';

abstract final class AppNavigation {
  static void backToHome() {
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().selectNavTab(0);
    }
    Get.until((route) => route.settings.name == '/home');
  }
}
