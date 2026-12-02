import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/localization/app_translator.dart';

class BusFeatureTags extends StatelessWidget {
  const BusFeatureTags({super.key, required this.features});

  final List<String> features;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: features.map((f) => _featureChip(context, f)).toList(),
    );
  }

  Widget _featureChip(BuildContext context, String feature) {
    final bool isDark = AppTheme.isDark(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : const Color(0xFFEAF2FE),
        borderRadius: BorderRadius.circular(22),
        border: isDark ? Border.all(color: AppColors.borderDark) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_featureIcon(feature), size: 16, color: AppTheme.iconColor(context)),
          const SizedBox(width: 6),
          Text(
            AppTranslator.text(feature),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.titleColor(context),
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
