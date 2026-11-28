import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';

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
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE6ECF4)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          _detailRow(Icons.directions_bus_outlined, 'Boarding:', boardingPoint),
          const Divider(height: 1, color: Color(0xFFE9EFF7)),
          _detailRow(Icons.location_on_outlined, 'Drop-off:', dropOffPoint),
          const Divider(height: 1, color: Color(0xFFE9EFF7)),
          _detailRow(Icons.alt_route_rounded, 'Stops:', stops),
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: Color(0xFFEAF2FE),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.navy, size: 19),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.deepNavy,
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
