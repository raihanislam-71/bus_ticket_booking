import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';

/// Legend row showing Available, Selected, and Booked seat color indicators.
class SeatLegendRow extends StatelessWidget {
  const SeatLegendRow({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _LegendItem(color: Color(0xFFDEE8F7), label: 'Available'),
        _LegendItem(color: Color(0xFFFFD8B0), label: 'Pending'),
        _LegendItem(color: Color(0xFF9BE3A3), label: 'Booked'),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}
