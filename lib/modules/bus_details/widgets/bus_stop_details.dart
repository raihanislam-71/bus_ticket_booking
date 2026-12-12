import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/widgets/location_text.dart';

class BusStopDetails extends StatelessWidget {
  const BusStopDetails({
    super.key,
    required this.boardingPoint,
    required this.dropOffPoint,
    required this.stops,
  });

  final String boardingPoint;
  final String dropOffPoint;
  final String stops;

  @override
  Widget build(BuildContext context) {
    final Color borderColor = AppTheme.borderColor(context);
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardBg(context),
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          _detailRow(
            context,
            Icons.directions_bus_outlined,
            'boarding_label'.tr,
            boardingPoint,
          ),
          Divider(height: 1, color: borderColor),
          _detailRow(
            context,
            Icons.location_on_outlined,
            'drop_off_label'.tr,
            dropOffPoint,
          ),
          Divider(height: 1, color: borderColor),
          _detailRow(context, Icons.alt_route_rounded, 'stops_label'.tr, stops),
        ],
      ),
    );
  }

  Widget _detailRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    final bool isDark = AppTheme.isDark(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: isDark ? AppColors.scaffoldDark : const Color(0xFFEAF2FE),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppTheme.iconColor(context), size: 19),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.mutedColor(context),
                  ),
                ),
                const SizedBox(height: 2),
                LocationText(
                  text: value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.titleColor(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
