import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';

/// Toggle pill row switching between One Way and Round Trip.
class TripTypeToggle extends StatelessWidget {
  const TripTypeToggle({
    super.key,
    required this.isRoundTrip,
    required this.onChanged,
  });

  final bool isRoundTrip;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _TripPill(
            label: 'one_way'.tr,
            isSelected: !isRoundTrip,
            onTap: () => onChanged(false),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _TripPill(
            label: 'round_trip'.tr,
            isSelected: isRoundTrip,
            onTap: () => onChanged(true),
          ),
        ),
      ],
    );
  }
}

class _TripPill extends StatelessWidget {
  const _TripPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isDark = AppTheme.isDark(context);
    final Color activeBg = isDark ? AppColors.blue : AppColors.navy;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? activeBg : AppTheme.cardBg(context),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected
                ? activeBg
                : (isDark ? AppColors.borderDark : const Color(0xFFDCE4F0)),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isSelected ? AppColors.white : AppTheme.titleColor(context),
          ),
        ),
      ),
    );
  }
}
