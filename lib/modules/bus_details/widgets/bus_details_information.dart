import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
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

  String get boardingPoint =>
      bus.boardingPoint.isEmpty ? origin : bus.boardingPoint;
  String get dropOffPoint =>
      bus.dropOffPoint.isEmpty ? destination : bus.dropOffPoint;
  String get stops =>
      bus.stops.isEmpty ? 'No stops listed' : bus.stops.join(' - ');

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, -26),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              bus.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 25,
                height: 1.15,
                fontWeight: FontWeight.w800,
                color: AppColors.deepNavy,
              ),
            ),
            const SizedBox(height: 10),
            _ratingRow(),
            const SizedBox(height: 14),
            _categoryTag(),
            const SizedBox(height: 14),
            _price(),
            const SizedBox(height: 20),
            BusRouteCard(bus: bus, origin: origin, destination: destination),
            const SizedBox(height: 20),
            BusStopDetails(
              boardingPoint: boardingPoint,
              dropOffPoint: dropOffPoint,
              stops: stops,
            ),
            const SizedBox(height: 20),
            const Text(
              'Bus features',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.deepNavy,
              ),
            ),
            const SizedBox(height: 10),
            BusFeatureTags(features: bus.features),
          ],
        ),
      ),
    );
  }

  Widget _ratingRow() {
    return Row(
      children: [
        const Icon(Icons.star_rounded, color: AppColors.orange, size: 20),
        const SizedBox(width: 5),
        Text(
          '${bus.rating}',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.deepNavy,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            bus.reviewsLabel,
            style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
          ),
        ),
        TextButton(
          onPressed: onSeeAllReviews,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.deepNavy,
            padding: EdgeInsets.zero,
            minimumSize: const Size(44, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('See all'),
              SizedBox(width: 2),
              Icon(Icons.chevron_right_rounded, size: 18),
            ],
          ),
        ),
      ],
    );
  }

  Widget _categoryTag() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FE),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        bus.category,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.deepNavy,
        ),
      ),
    );
  }

  Widget _price() {
    final oldPrice = bus.formattedOldPrice;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text(
          'Price per seat',
          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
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
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.textMuted,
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
