import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';

class BusFeatureTags extends StatelessWidget {
  const BusFeatureTags({super.key, required this.features});

  final List<String> features;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: features.map(_featureChip).toList(),
    );
  }

  Widget _featureChip(String feature) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FE),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_featureIcon(feature), size: 16, color: AppColors.navy),
          const SizedBox(width: 6),
          Text(
            feature,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.deepNavy,
            ),
          ),
        ],
      ),
    );
  }

  static IconData _featureIcon(String feature) =>
      switch (feature.toLowerCase()) {
        'ac' => Icons.ac_unit_rounded,
        'wifi' => Icons.wifi_rounded,
        'comfortable' => Icons.event_seat_outlined,
        'sleeper' => Icons.bed_rounded,
        _ => Icons.check_circle_outline_rounded,
      };
}
