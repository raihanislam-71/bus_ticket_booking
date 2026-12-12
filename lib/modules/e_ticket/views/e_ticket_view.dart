import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/localization/app_translator.dart';
import '../../../core/widgets/location_text.dart';
import '../controllers/e_ticket_controller.dart';
import '../widgets/ticket_action_buttons.dart';
import '../widgets/ticket_qr_code.dart';
import '../widgets/success_icon_animation.dart';

class ETicketView extends StatelessWidget {
  const ETicketView({super.key});

  @override
  Widget build(BuildContext context) {
    final Color titleColor = AppTheme.titleColor(context);
    final Color subtitleColor = AppTheme.mutedColor(context);

    return GetBuilder<ETicketController>(
      builder: (controller) => Scaffold(
        backgroundColor: AppTheme.scaffoldBg(context),
        appBar: AppBar(
          backgroundColor: AppTheme.scaffoldBg(context),
          surfaceTintColor: AppTheme.scaffoldBg(context),
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            onPressed: controller.goHome,
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: titleColor,
              size: 19,
            ),
          ),
          title: Text(
            'e_ticket'.tr,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: titleColor,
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
                  if (controller.isExpired)
                    const Icon(
                      Icons.event_busy_rounded,
                      color: AppColors.dangerRed,
                      size: 64,
                    )
                  else
                    const SuccessIconAnimation(),
                  const SizedBox(height: 12),
                  Text(
                    controller.isExpired
                        ? 'ticket_expired_title'.tr
                        : 'booking_confirmed'.tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      color: controller.isExpired
                          ? AppColors.dangerRed
                          : titleColor,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    controller.isExpired
                        ? 'ticket_expired_msg'.tr
                        : 'demo_booking_ready'.tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.4,
                      color: subtitleColor,
                    ),
                  ),
                  const SizedBox(height: 22),
                  TicketQrCode(bookingId: controller.bookingId),
                  const SizedBox(height: 16),
                  Text(
                    'booking_id'.tr,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    controller.bookingId,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, color: subtitleColor),
                  ),
                  const SizedBox(height: 12),
                  LocationText(
                    text: controller.ticket.route,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${AppTranslator.text(controller.ticket.busName)} • ${controller.ticket.departureTime}',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: subtitleColor),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${'travel_date_label'.tr}: ${controller.travelDateLabel}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${'seats_label'.tr}: ${controller.selectedSeatsLabel}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 28),
                  TicketActionButtons(
                    onDownload: controller.downloadTicket,
                    onShare: controller.shareTicket,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
