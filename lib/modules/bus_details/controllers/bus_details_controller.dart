import 'package:get/get.dart';

import '../../home/models/bus_model.dart';

class BusDetailsController extends GetxController {
  late final BusModel bus;

  @override
  void onInit() {
    super.onInit();
    final arguments = Get.arguments;
    if (arguments is! BusModel) {
      throw ArgumentError.value(
        arguments,
        'arguments',
        'Bus details requires a BusModel.',
      );
    }
    bus = arguments;
  }

  String get origin => _routePlaces.first;
  String get destination => _routePlaces.last;

  List<String> get _routePlaces {
    final places = bus.route.split('→').map((place) => place.trim()).toList();
    if (places.length < 2 || places.any((place) => place.isEmpty)) {
      return [bus.route, 'Destination'];
    }
    return [places.first, places.last];
  }

  void selectSeats() {
    Get.toNamed('/select-seats', arguments: bus);
  }

  void showAllReviews() {
    Get.toNamed('/bus-reviews', arguments: bus);
  }
}
