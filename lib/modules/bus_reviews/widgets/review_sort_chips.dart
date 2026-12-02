import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../controllers/bus_reviews_controller.dart';

class ReviewSortChips extends StatelessWidget {
  const ReviewSortChips({
    super.key,
    required this.selectedSort,
    required this.onSelect,
  });

  final ReviewSort selectedSort;
  final ValueChanged<ReviewSort> onSelect;

  @override
  Widget build(BuildContext context) {
    final bool isDark = AppTheme.isDark(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: ReviewSort.values
            .map((sort) => _chip(context, sort, isDark))
            .toList(),
      ),
    );
  }

  Widget _chip(BuildContext context, ReviewSort sort, bool isDark) {
    final selected = sort == selectedSort;
    final Color bg = selected
        ? (isDark ? AppColors.navy : const Color(0xFFEAF2FE))
        : AppTheme.cardBg(context);
    final Color border = selected
        ? (isDark ? AppColors.paleBlue : AppColors.navy.withValues(alpha: 0.35))
        : AppTheme.borderColor(context);

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: () => onSelect(sort),
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(color: border),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Text(
            _label(sort),
            style: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: AppTheme.titleColor(context),
            ),
          ),
        ),
      ),
    );
  }

  String _label(ReviewSort sort) {
    return switch (sort) {
      ReviewSort.mostRecent => 'most_recent'.tr,
      ReviewSort.highestRating => 'highest_rated'.tr,
      ReviewSort.lowestRating => 'lowest_rated'.tr,
    };
  }
}
