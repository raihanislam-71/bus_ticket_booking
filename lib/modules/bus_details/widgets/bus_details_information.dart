import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/localization/app_translator.dart';
import '../../home/models/bus_model.dart';
import 'bus_feature_tags.dart';
import 'bus_route_card.dart';
import 'bus_stop_details.dart';

class BusDetailsInformation extends StatelessWidget {
  const BusDetailsInformation({
    super.key,
    required this.bus,
    required this.travelDateLabel,
    required this.rating,
    required this.reviewsLabel,
    required this.origin,
    required this.destination,
    required this.onSeeAllReviews,
  });

  final BusModel bus;
  final String travelDateLabel;
  final double rating;
  final String reviewsLabel;
  final String origin;
  final String destination;
  final VoidCallback onSeeAllReviews;

  String get boardingPoint => AppTranslator.text(
      bus.boardingPoint.isEmpty ? origin : bus.boardingPoint);
  String get dropOffPoint => AppTranslator.text(
      bus.dropOffPoint.isEmpty ? destination : bus.dropOffPoint);
  String get stops => bus.stops.isEmpty
      ? 'no_stops_listed'.tr
      : bus.stops.map(AppTranslator.text).join(' - ');

  @override
  Widget build(BuildContext context) {
    final Color titleColor = AppTheme.titleColor(context);
    return Transform.translate(
      offset: const Offset(0, -26),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        decoration: BoxDecoration(
          color: AppTheme.scaffoldBg(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppTranslator.text(bus.route),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 24,
                height: 1.15,
                fontWeight: FontWeight.w800,
                color: titleColor,
              ),
            ),
            const SizedBox(height: 8),
            _busNameAndTagRow(context, titleColor),
            const SizedBox(height: 10),
            _ratingRow(context),
            const SizedBox(height: 10),
            _dateRow(context),
            const SizedBox(height: 12),
            _price(context),
            const SizedBox(height: 20),
            BusRouteCard(bus: bus, origin: origin, destination: destination),
            const SizedBox(height: 20),
            BusStopDetails(
              boardingPoint: boardingPoint,
              dropOffPoint: dropOffPoint,
              stops: stops,
            ),
            const SizedBox(height: 20),
            Text(
              'bus_features'.tr,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: titleColor,
              ),
            ),
            const SizedBox(height: 10),
            BusFeatureTags(features: bus.features),
          ],
        ),
      ),
    );
  }

  String? get _categoryTag {
    final lower = bus.category.trim().toLowerCase();
    if (lower.contains('non ac') || lower.contains('non-ac')) return null;
    if (lower.contains('sleeper')) return 'Sleeper';
    if (lower.contains('ac')) return 'AC';
    return null;
  }

  Widget _busNameAndTagRow(BuildContext context, Color titleColor) {
    final tag = _categoryTag;
    final bool isDark = AppTheme.isDark(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            AppTranslator.text(bus.name),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: titleColor,
            ),
          ),
        ),
        if (tag != null) ...[
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isDark ? AppColors.blue : AppColors.navy,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: (isDark ? AppColors.blue : AppColors.navy)
                      .withValues(alpha: 0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  tag == 'Sleeper'
                      ? Icons.airline_seat_flat_rounded
                      : Icons.ac_unit_rounded,
                  color: AppColors.white,
                  size: 16,
                ),
                const SizedBox(width: 5),
                Text(
                  tag,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _dateRow(BuildContext context) {
    final Color accent = AppTheme.iconColor(context);
    return Row(
      children: [
        Icon(Icons.calendar_today_rounded, color: accent, size: 16),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            travelDateLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.titleColor(context),
            ),
          ),
        ),
        const SizedBox(width: 8),
        _scheduleTag(context),
      ],
    );
  }

  Widget _scheduleTag(BuildContext context) {
    final bool isDark = AppTheme.isDark(context);
    final Color tagColor = isDark ? AppColors.paleBlue : AppColors.blue;
    final String label = bus.scheduleIntervalDays == 1
        ? 'runs_daily'.tr
        : 'runs_every_days'.trParams({
            'days': '${bus.scheduleIntervalDays}',
          });

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: tagColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: tagColor,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _ratingRow(BuildContext context) {
    final Color titleColor = AppTheme.titleColor(context);
    final Color mutedColor = AppTheme.mutedColor(context);
    return Row(
      children: [
        const Icon(Icons.star_rounded, color: AppColors.orange, size: 20),
        const SizedBox(width: 5),
        Text(
          '$rating',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: titleColor,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            AppTranslator.text(reviewsLabel),
            style: TextStyle(fontSize: 14, color: mutedColor),
          ),
        ),
        TextButton(
          onPressed: onSeeAllReviews,
          style: TextButton.styleFrom(
            foregroundColor: AppTheme.iconColor(context),
            padding: EdgeInsets.zero,
            minimumSize: const Size(44, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('see_all'.tr),
              const SizedBox(width: 2),
              const Icon(Icons.chevron_right_rounded, size: 18),
            ],
          ),
        ),
      ],
    );
  }

  Widget _price(BuildContext context) {
    final oldPrice = bus.formattedOldPrice;
    final Color mutedColor = AppTheme.mutedColor(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'price_per_seat'.tr,
          style: TextStyle(fontSize: 12, color: mutedColor),
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              bus.formattedPrice,
              style: const TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.w800,
                color: AppColors.orange,
              ),
            ),
            if (oldPrice != null) ...[
              const SizedBox(width: 10),
              Text(
                oldPrice,
                style: TextStyle(
                  fontSize: 16,
                  color: mutedColor,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
