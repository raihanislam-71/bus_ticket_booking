import 'package:get/get.dart';
import 'package:file_saver/file_saver.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/utils/app_navigation.dart';
import '../../../core/models/booked_ticket.dart';
import '../../../core/services/ticket_document_service.dart';
import '../../../core/utils/app_snackbar.dart';

class ETicketController extends GetxController {
  late final BookedTicket ticket;

  String get bookingId => ticket.bookingId;
  String get selectedSeatsLabel => ticket.seats.join(', ');
  String get travelDateLabel => ticket.formattedTravelDate;
  bool get isExpired => ticket.isExpired;

  @override
  void onInit() {
    super.onInit();
    final arguments = Get.arguments;
    if (arguments is! BookedTicket) {
      throw ArgumentError.value(
        arguments,
        'arguments',
        'E-Ticket requires a booked ticket.',
      );
    }
    ticket = arguments;
  }

  Future<void> downloadTicket() async {
    try {
      final bytes = await Get.find<TicketDocumentService>().createPdf(ticket);
      final savedPath = await FileSaver.instance.saveAs(
        name: ticket.bookingId,
        bytes: bytes,
        fileExtension: 'pdf',
        mimeType: MimeType.pdf,
        dialogTitle: 'Save E-Ticket',
      );
      if (savedPath == null) {
        AppSnackbar.info('download_cancelled'.tr, 'ticket_not_saved_msg'.tr);
        return;
      }
      AppSnackbar.success('ticket_downloaded'.tr, 'pdf_ticket_ready'.tr);
    } on Exception catch (error) {
      AppSnackbar.error('download_failed'.tr, error.toString());
    }
  }

  Future<void> shareTicket() async {
    try {
      final bytes = await Get.find<TicketDocumentService>().createPdf(ticket);
      final result = await SharePlus.instance.share(
        ShareParams(
          title: 'E-Ticket ${ticket.bookingId}',
          text: 'My Rai Bus ticket: ${ticket.bookingId}',
          files: [XFile.fromData(bytes, mimeType: 'application/pdf')],
          fileNameOverrides: ['${ticket.bookingId}.pdf'],
        ),
      );
      if (result.status == ShareResultStatus.unavailable) {
        AppSnackbar.error('share_unavailable'.tr, 'no_sharing_app'.tr);
      }
    } on Exception catch (error) {
      AppSnackbar.error('share_failed'.tr, error.toString());
    }
  }

  void goHome() {
    AppNavigation.backToHome();
  }
}
