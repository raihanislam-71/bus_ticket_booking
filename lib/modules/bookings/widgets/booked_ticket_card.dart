import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/localization/app_translator.dart';
import '../../../core/models/booked_ticket.dart';
import '../../../core/widgets/location_text.dart';

/// Card displaying a booked ticket with route, seats, price, date, and schedule.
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
    final Color dividerColor =
        isDark ? AppColors.borderDark : const Color(0xFFE8EEF7);

    return Material(
      color: AppTheme.cardBg(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: dividerColor),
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
              _buildHeader(titleColor, mutedColor, accentColor),
              const SizedBox(height: 12),
              _buildRouteSection(titleColor, mutedColor, accentColor),
              Divider(height: 24, thickness: 1, color: dividerColor),
              _buildSeatsAndPriceRow(
                titleColor,
                mutedColor,
                accentColor,
                dividerColor,
              ),
              const SizedBox(height: 14),
              _buildScheduleRow(titleColor, mutedColor, accentColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Color titleColor, Color mutedColor, Color accentColor) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.14),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.confirmation_number_outlined,
            color: accentColor,
            size: 16,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            ticket.bookingId,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: titleColor,
            ),
          ),
        ),
        if (ticket.isExpired) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.dangerRed.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.alarm_rounded,
                  size: 13,
                  color: AppColors.dangerRed,
                ),
                const SizedBox(width: 4),
                Text(
                  'ticket_expired'.tr,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.dangerRed,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
        ],
        Icon(Icons.chevron_right_rounded, color: mutedColor, size: 20),
      ],
    );
  }

  Widget _buildRouteSection(
    Color titleColor,
    Color mutedColor,
    Color accentColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.location_on_rounded, color: accentColor, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: LocationText(
                text: ticket.route,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(left: 26),
          child: Text(
            AppTranslator.text(ticket.busName),
            style: TextStyle(fontSize: 13.5, color: mutedColor),
          ),
        ),
      ],
    );
  }

  Widget _buildSeatsAndPriceRow(
    Color titleColor,
    Color mutedColor,
    Color accentColor,
    Color dividerColor,
  ) {
    return Row(
      children: [
        Expanded(
          child: _infoCell(
            icon: Icons.event_seat_rounded,
            iconColor: accentColor,
            label: 'seats_label'.tr,
            labelColor: mutedColor,
            value: ticket.seats.join(', '),
            valueColor: titleColor,
            valueSize: 15,
            valueWeight: FontWeight.w700,
          ),
        ),
        Container(
          width: 1,
          height: 34,
          margin: const EdgeInsets.symmetric(horizontal: 12),
          color: dividerColor,
        ),
        Expanded(
          child: _infoCell(
            icon: Icons.toll_rounded,
            iconColor: accentColor,
            label: 'price'.tr,
            labelColor: mutedColor,
            value: '${ticket.currency} ${_groupDigits(ticket.totalAmount)}',
            valueColor: accentColor,
            valueSize: 16,
            valueWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _buildScheduleRow(
    Color titleColor,
    Color mutedColor,
    Color accentColor,
  ) {
    return Row(
      children: [
        Expanded(
          child: _infoCell(
            icon: Icons.calendar_today_outlined,
            iconColor: accentColor,
            label: 'travel_date_label'.tr,
            labelColor: mutedColor,
            value: ticket.formattedTravelDate,
            valueColor: titleColor,
            valueSize: 13,
            valueWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _infoCell(
            icon: Icons.access_time_rounded,
            iconColor: accentColor,
            label: '${'departure_label'.tr} • ${'arrival_label'.tr}',
            labelColor: mutedColor,
            value: '${ticket.departureTime} • ${ticket.arrivalTime}',
            valueColor: titleColor,
            valueSize: 13,
            valueWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _infoCell({
    required IconData icon,
    required Color iconColor,
    required String label,
    required Color labelColor,
    required String value,
    required Color valueColor,
    required double valueSize,
    required FontWeight valueWeight,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, color: iconColor, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: labelColor),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: valueSize,
                  fontWeight: valueWeight,
                  color: valueColor,
                ),
              ),
            ],
          ),
        ),
      ],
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
