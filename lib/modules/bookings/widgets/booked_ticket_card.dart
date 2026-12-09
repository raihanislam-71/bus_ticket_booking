import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/localization/app_translator.dart';
import '../../../core/models/booked_ticket.dart';

class BookedTicketCard extends StatelessWidget {
  const BookedTicketCard({
    super.key,
    required this.ticket,
    required this.onTap,
    this.onLongPress,
  });

  final BookedTicket ticket;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final bool isDark = AppTheme.isDark(context);
    final Color titleColor = AppTheme.titleColor(context);
    final Color mutedColor = AppTheme.mutedColor(context);
    final Color accentColor = AppTheme.iconColor(context);

    return Material(
      color: AppTheme.cardBg(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: isDark
            ? const BorderSide(color: AppColors.borderDark)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.confirmation_number_outlined,
                    color: accentColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      ticket.bookingId,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                      ),
                    ),
                  ),
                  if (ticket.isExpired) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.dangerRed.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'ticket_expired'.tr,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.dangerRed,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Icon(
                    Icons.chevron_right_rounded,
                    color: mutedColor,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                AppTranslator.text(ticket.busName),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                AppTranslator.text(ticket.route),
                style: TextStyle(
                  fontSize: 14,
                  color: mutedColor,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${'seats_label'.tr}: ${ticket.seats.join(', ')}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: titleColor,
                      ),
                    ),
                  ),
                  Text(
                    '${ticket.currency} ${_groupDigits(ticket.totalAmount)}',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: accentColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${'travel_date_label'.tr}: ${ticket.formattedTravelDate}',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${'departure_label'.tr}: ${ticket.departureTime} • ${ticket.arrivalTime}',
                style: TextStyle(
                  fontSize: 12,
                  color: mutedColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _groupDigits(int value) {
    final digits = value.toString();
    if (digits.length <= 3) return digits;
    final firstGroup = digits.length % 3 == 0 ? 3 : digits.length % 3;
    final groups = <String>[digits.substring(0, firstGroup)];
    for (var index = firstGroup; index < digits.length; index += 3) {
      groups.add(digits.substring(index, index + 3));
    }
    return groups.join(',');
  }
}
