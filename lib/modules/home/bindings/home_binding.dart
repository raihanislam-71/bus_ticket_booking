import 'package:get/get.dart';

import '../../bookings/controllers/bookings_controller.dart';
import '../../search_buses/controllers/search_buses_controller.dart';
import '../controllers/home_controller.dart';

/// Dependency binding for the home module.
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(HomeController.new);
    Get.lazyPut<SearchBusesController>(SearchBusesController.new);
    Get.lazyPut<BookingsController>(BookingsController.new);
  }
}
