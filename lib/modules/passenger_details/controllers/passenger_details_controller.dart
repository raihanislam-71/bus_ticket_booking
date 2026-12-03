import 'package:get/get.dart';

import '../../../core/utils/app_snackbar.dart';
import '../../home/models/bus_model.dart';
import '../models/passenger_model.dart';

class PassengerDetailsController extends GetxController {
  late final BusModel bus;
  late final List<int> selectedSeats;
  late final String? travelDate;
  late final List<PassengerModel> passengers;

  @override
  void onInit() {
    super.onInit();
    final arguments = Get.arguments;
    if (arguments is! Map ||
        arguments['bus'] is! BusModel ||
        arguments['selectedSeats'] is! List<int>) {
      throw ArgumentError.value(
        arguments,
        'arguments',
        'Passenger details requires a bus and selected seat numbers.',
      );
    }

    bus = arguments['bus'] as BusModel;
    selectedSeats = List<int>.unmodifiable(
      arguments['selectedSeats'] as List<int>,
    );
    travelDate = arguments['travelDate'] as String?;
    passengers = List.generate(selectedSeats.length, (_) => PassengerModel());
  }

  String get selectedSeatsLabel => selectedSeats.join(', ');

  void setGender(int index, PassengerGender gender) {
    passengers[index].gender = gender;
    update();
  }

  void proceedToPayment() {
    for (var index = 0; index < passengers.length; index++) {
      final passenger = passengers[index];
      if (passenger.nameController.text.trim().isEmpty) {
        AppSnackbar.error(
          '${'passenger'.tr} ${index + 1}',
          'enter_passenger_name'.tr,
        );
        return;
      }
      if (passenger.gender == null) {
        AppSnackbar.error(
          '${'passenger'.tr} ${index + 1}',
          'select_gender'.tr,
        );
        return;
      }
    }
    Get.toNamed(
      '/payment',
      arguments: {
        'bus': bus,
        'selectedSeats': selectedSeats,
        'travelDate': travelDate,
        'passengers': passengers
            .map(
              (passenger) => {
                'name': passenger.nameController.text.trim(),
                'gender': passenger.gender!.name,
              },
            )
            .toList(),
      },
    );
  }

  @override
  void onClose() {
    for (final passenger in passengers) {
      passenger.dispose();
    }
    super.onClose();
  }
}
