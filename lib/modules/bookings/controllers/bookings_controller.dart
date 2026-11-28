import 'package:get/get.dart';

import '../../../core/models/booked_ticket.dart';
import '../../../core/utils/app_navigation.dart';
import '../../../core/services/booking_storage_service.dart';
import '../../../core/utils/app_snackbar.dart';

class BookingsController extends GetxController {
  final List<BookedTicket> tickets = [];
  bool isLoading = true;
  String? loadError;

  @override
  void onInit() {
    super.onInit();
    loadTickets();
  }

  Future<void> loadTickets() async {
    isLoading = true;
    loadError = null;
    update();
    try {
      tickets
        ..clear()
        ..addAll(await Get.find<BookingStorageService>().getTickets());
    } on Exception catch (error) {
      loadError = error.toString();
      AppSnackbar.error('Could not load bookings', loadError!);
    } finally {
      isLoading = false;
      update();
    }
  }

  void openTicket(BookedTicket ticket) {
    Get.toNamed('/e-ticket', arguments: ticket);
  }

  void selectNavTab(int index) {
    if (index == 0) {
      AppNavigation.backToHome();
    } else if (index == 1) {
      Get.toNamed('/search-buses');
    }
  }
}
