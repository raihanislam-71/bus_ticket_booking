import 'package:get/get.dart';

import '../controllers/bus_reviews_controller.dart';

class BusReviewsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BusReviewsController>(BusReviewsController.new);
  }
}
