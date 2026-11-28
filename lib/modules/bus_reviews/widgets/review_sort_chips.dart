import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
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
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: ReviewSort.values.map(_chip).toList()),
    );
  }

  Widget _chip(ReviewSort sort) {
    final selected = sort == selectedSort;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: () => onSelect(sort),
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFEAF2FE) : AppColors.white,
            border: Border.all(
              color: selected
                  ? AppColors.navy.withValues(alpha: 0.35)
                  : const Color(0xFFD8E3F2),
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Text(
            _label(sort),
            style: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: AppColors.deepNavy,
            ),
          ),
        ),
      ),
    );
  }

  String _label(ReviewSort sort) {
    return switch (sort) {
      ReviewSort.mostRecent => 'Most Recent',
      ReviewSort.highestRating => 'Highest Rating',
      ReviewSort.lowestRating => 'Lowest Rating',
    };
  }
}
