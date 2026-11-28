import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';

class ReviewSummaryCard extends StatelessWidget {
  const ReviewSummaryCard({
    super.key,
    required this.rating,
    required this.reviewCount,
  });

  final double rating;
  final String reviewCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Column(
              children: [
                Text(
                  rating.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 44,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    color: AppColors.deepNavy,
                  ),
                ),
                const SizedBox(height: 8),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.star_rounded, color: AppColors.orange, size: 17),
                    Icon(Icons.star_rounded, color: AppColors.orange, size: 17),
                    Icon(Icons.star_rounded, color: AppColors.orange, size: 17),
                    Icon(Icons.star_rounded, color: AppColors.orange, size: 17),
                    Icon(Icons.star_rounded, color: AppColors.orange, size: 17),
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  reviewCount,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 104,
            margin: const EdgeInsets.symmetric(horizontal: 14),
            color: const Color(0xFFDCE5F2),
          ),
          Expanded(
            flex: 6,
            child: Column(
              children: [
                _RatingBar(rating: 5, percentage: 87),
                _RatingBar(rating: 4, percentage: 10),
                _RatingBar(rating: 3, percentage: 1),
                _RatingBar(rating: 2, percentage: 1),
                _RatingBar(rating: 1, percentage: 1),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RatingBar extends StatelessWidget {
  const _RatingBar({required this.rating, required this.percentage});

  final int rating;
  final int percentage;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 19,
      child: Row(
        children: [
          SizedBox(
            width: 12,
            child: Text(
              '$rating',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.deepNavy,
              ),
            ),
          ),
          const Icon(Icons.star_rounded, color: AppColors.orange, size: 14),
          const SizedBox(width: 7),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: percentage / 100,
                minHeight: 5,
                backgroundColor: const Color(0xFFE9EFF8),
                valueColor: const AlwaysStoppedAnimation(AppColors.orange),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 28,
            child: Text(
              '$percentage%',
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}
