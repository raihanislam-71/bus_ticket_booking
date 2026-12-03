import 'package:get/get.dart';

import '../../../core/models/booked_ticket.dart';
import '../../../core/services/booking_storage_service.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/utils/app_navigation.dart';
import '../../../core/utils/app_snackbar.dart';

class BookingsController extends GetxController {
  final List<BookedTicket> tickets = [];
  bool isLoading = true;
  String? loadError;

  @override
  void onInit() {
    super.onInit();
    Get.find<BookingStorageService>().clearNewBooking();
    loadTickets();
  }

  Future<void> loadTickets() async {
    isLoading = true;
    loadError = null;
    update();
    try {
      final storage = Get.find<BookingStorageService>();
      final firestore = Get.find<FirestoreService>();
      await storage.clearNewBooking();
      final remoteTickets = firestore.currentUid != null
          ? await firestore.fetchUserBookings()
          : const <BookedTicket>[];
      final loaded = remoteTickets.isNotEmpty
          ? remoteTickets
          : await storage.getTickets();
      tickets
        ..clear()
        ..addAll(loaded);
    } on Exception catch (error) {
      loadError = error.toString();
      AppSnackbar.error('could_not_load_bookings'.tr, loadError!);
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<void> deleteTicket(BookedTicket ticket) async {
    await Get.find<FirestoreService>().deleteBooking(ticket.bookingId);
    await Get.find<BookingStorageService>().deleteTicket(ticket.bookingId);
    tickets.removeWhere((item) => item.bookingId == ticket.bookingId);
    update();
    AppSnackbar.success('success'.tr, 'booking_deleted'.tr);
  }

  void openTicket(BookedTicket ticket) {
    Get.toNamed('/e-ticket', arguments: ticket);
  }

  void selectNavTab(int index) {
    if (index == 0) {
      AppNavigation.backToHome();
    } else if (index == 1) {
      Get.toNamed('/search-buses');
    } else if (index == 3) {
      Get.toNamed('/profile');
    }
  }
}
