import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../models/bus_review.dart';

class BusReviewCard extends StatelessWidget {
  const BusReviewCard({super.key, required this.review});

  final BusReview review;

  @override
  Widget build(BuildContext context) {
    final bool isDark = AppTheme.isDark(context);
    final Color cardColor = AppTheme.cardBg(context);
    final Color titleColor = AppTheme.titleColor(context);
    final Color mutedColor = AppTheme.mutedColor(context);
    final Color borderColor =
        isDark ? AppColors.borderDark : const Color(0xFFDCE6F5);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  review.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                  ),
                ),
              ),
              _stars(),
              const SizedBox(width: 8),
              Text(
                _dateLabel,
                style: TextStyle(
                  fontSize: 10,
                  color: mutedColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            review.comment,
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: titleColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _stars() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        5,
        (index) => Icon(
          index < review.rating
              ? Icons.star_rounded
              : Icons.star_border_rounded,
          size: 15,
          color: AppColors.orange,
        ),
      ),
    );
  }

  String get _dateLabel {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${review.date.day} ${months[review.date.month - 1]} ${review.date.year}';
  }
}
