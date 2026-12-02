import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';

class ReviewSummaryCard extends StatelessWidget {
  const ReviewSummaryCard({
    super.key,
    required this.rating,
    required this.reviewCount,
    required this.ratingPercentages,
  });

  final double rating;
  final String reviewCount;
  final Map<int, int> ratingPercentages;

  @override
  Widget build(BuildContext context) {
    final bool isDark = AppTheme.isDark(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.cardBg(context),
        borderRadius: BorderRadius.circular(22),
        border: isDark ? Border.all(color: AppColors.borderDark) : null,
        boxShadow: isDark
            ? null
            : [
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
                  style: TextStyle(
                    fontSize: 44,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.titleColor(context),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    final star = index + 1;
                    final IconData icon;
                    if (rating >= star) {
                      icon = Icons.star_rounded;
                    } else if (rating >= star - 0.5) {
                      icon = Icons.star_half_rounded;
                    } else {
                      icon = Icons.star_outline_rounded;
                    }
                    return Icon(icon, color: AppColors.orange, size: 17);
                  }),
                ),
                const SizedBox(height: 7),
                Text(
                  reviewCount,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.mutedColor(context),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 104,
            margin: const EdgeInsets.symmetric(horizontal: 14),
            color: AppTheme.borderColor(context),
          ),
          Expanded(
            flex: 6,
            child: Column(
              children: [
                for (var star = 5; star >= 1; star--)
                  _RatingBar(
                    rating: star,
                    percentage: ratingPercentages[star] ?? 0,
                  ),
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
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppTheme.titleColor(context),
              ),
            ),
          ),
          const Icon(Icons.star_rounded, color: AppColors.orange, size: 14),
          const SizedBox(width: 7),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: percentage / 100),
                duration: const Duration(milliseconds: 650),
                curve: Curves.easeOutCubic,
                builder: (_, animatedValue, _) => LinearProgressIndicator(
                  value: animatedValue,
                  minHeight: 5,
                  backgroundColor: AppTheme.isDark(context)
                      ? AppColors.borderDark
                      : const Color(0xFFE9EFF8),
                  valueColor: const AlwaysStoppedAnimation(AppColors.orange),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 28,
            child: Text(
              '$percentage%',
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 10,
                color: AppTheme.mutedColor(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
