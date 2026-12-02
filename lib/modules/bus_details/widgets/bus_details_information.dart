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
    required this.origin,
    required this.destination,
    required this.onSeeAllReviews,
  });

  final BusModel bus;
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
              AppTranslator.text(bus.name),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 25,
                height: 1.15,
                fontWeight: FontWeight.w800,
                color: titleColor,
              ),
            ),
            const SizedBox(height: 10),
            _ratingRow(context),
            const SizedBox(height: 14),
            _categoryTag(context),
            const SizedBox(height: 14),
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

  Widget _ratingRow(BuildContext context) {
    final Color titleColor = AppTheme.titleColor(context);
    final Color mutedColor = AppTheme.mutedColor(context);
    return Row(
      children: [
        const Icon(Icons.star_rounded, color: AppColors.orange, size: 20),
        const SizedBox(width: 5),
        Text(
          '${bus.rating}',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: titleColor,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            AppTranslator.text(bus.reviewsLabel),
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

  Widget _categoryTag(BuildContext context) {
    final bool isDark = AppTheme.isDark(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : const Color(0xFFEAF2FE),
        borderRadius: BorderRadius.circular(20),
        border: isDark ? Border.all(color: AppColors.borderDark) : null,
      ),
      child: Text(
        AppTranslator.text(bus.category),
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppTheme.titleColor(context),
        ),
      ),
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
