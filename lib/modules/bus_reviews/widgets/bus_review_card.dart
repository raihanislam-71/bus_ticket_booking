import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../models/bus_review.dart';

class BusReviewCard extends StatelessWidget {
  const BusReviewCard({super.key, required this.review});

  final BusReview review;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: const Color(0xFFDCE6F5)),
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
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepNavy,
                  ),
                ),
              ),
              _stars(),
              const SizedBox(width: 8),
              Text(
                _dateLabel,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            review.comment,
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: AppColors.deepNavy,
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
