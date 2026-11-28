import 'package:get/get.dart';

abstract final class AppNavigation {
  static void backToHome() {
    Get.until((route) => route.settings.name == '/home');
  }
}
