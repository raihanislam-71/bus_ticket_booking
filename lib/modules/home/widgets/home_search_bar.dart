import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';

/// Floating search bar overlapping the bottom of the hero banner.
class HomeSearchBar extends StatelessWidget {
  const HomeSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final bool isDark = AppTheme.isDark(context);
    final Color cardColor = isDark ? AppColors.cardDark : AppColors.white;
    final Color textColor = isDark ? AppColors.textLight : AppColors.deepNavy;
    final Color mutedColor =
        isDark ? AppColors.textMutedDark : AppColors.textMuted;

    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepNavy.withValues(alpha: isDark ? 0.25 : 0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: TextStyle(
          color: textColor,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: 'search_buses_hint'.tr,
          hintStyle: TextStyle(
            color: mutedColor,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          suffixIcon: Padding(
            padding: EdgeInsets.only(right: 12),
            child: Icon(
              Icons.search_rounded,
              color: AppColors.orange,
              size: 26,
            ),
          ),
        ),
      ),
    );
  }
}
