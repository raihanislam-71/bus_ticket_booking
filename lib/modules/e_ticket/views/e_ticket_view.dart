import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/e_ticket_controller.dart';
import '../widgets/ticket_action_buttons.dart';
import '../widgets/ticket_qr_code.dart';
import '../widgets/success_icon_animation.dart';

class ETicketView extends StatelessWidget {
  const ETicketView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ETicketController>(
      builder: (controller) => Scaffold(
        backgroundColor: AppColors.scaffoldLight,
        appBar: AppBar(
          backgroundColor: AppColors.scaffoldLight,
          surfaceTintColor: AppColors.scaffoldLight,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            onPressed: controller.goHome,
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.deepNavy,
              size: 19,
            ),
          ),
          title: const Text(
            'E-Ticket',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: AppColors.deepNavy,
            ),
          ),
        ),
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 20),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  const SuccessIconAnimation(),
                  const SizedBox(height: 12),
                  const Text(
                    'Booking Confirmed!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      color: AppColors.deepNavy,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Your demo booking is ready.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.4,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 22),
                  TicketQrCode(bookingId: controller.bookingId),
                  const SizedBox(height: 16),
                  const Text(
                    'Booking ID',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepNavy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    controller.bookingId,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 15, color: AppColors.navy),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Seats: ${controller.selectedSeatsLabel}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepNavy,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: TicketActionButtons(
          onDownload: controller.downloadTicket,
          onShare: controller.shareTicket,
        ),
      ),
    );
  }
}
