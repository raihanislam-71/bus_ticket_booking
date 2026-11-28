import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/constants/app_colors.dart';

class TicketQrCode extends StatelessWidget {
  const TicketQrCode({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(8),
    color: AppColors.white,
    child: QrImageView(
      data: bookingId,
      version: QrVersions.auto,
      size: 158,
      backgroundColor: AppColors.white,
    ),
  );
}
