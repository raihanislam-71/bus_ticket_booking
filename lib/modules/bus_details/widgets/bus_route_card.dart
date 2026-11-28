import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../home/models/bus_model.dart';

class BusRouteCard extends StatelessWidget {
  const BusRouteCard({
    super.key,
    required this.bus,
    required this.origin,
    required this.destination,
  });

  final BusModel bus;
  final String origin;
  final String destination;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: const Color(0xFFE6ECF4)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: AppColors.navy,
                size: 21,
              ),
              const SizedBox(width: 8),
              Expanded(child: _place(origin, CrossAxisAlignment.start)),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.textMuted,
                  size: 20,
                ),
              ),
              Expanded(child: _place(destination, CrossAxisAlignment.end)),
            ],
          ),
          const Divider(height: 24, color: Color(0xFFE9EFF7)),
          Row(
            children: [
              Expanded(
                child: _timePoint('Departs', bus.departs, Alignment.centerLeft),
              ),
              Expanded(child: _duration()),
              Expanded(
                child: _timePoint(
                  'Arrives',
                  bus.arrives,
                  Alignment.centerRight,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _place(String city, CrossAxisAlignment alignment) {
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(
          city,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: AppColors.deepNavy,
          ),
        ),
      ],
    );
  }

  Widget _timePoint(String label, String time, Alignment alignment) {
    return Column(
      crossAxisAlignment: alignment == Alignment.centerRight
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          time,
          maxLines: 1,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.deepNavy,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
        ),
      ],
    );
  }

  Widget _duration() {
    return Column(
      children: [
        Text(
          bus.duration,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.deepNavy,
          ),
        ),
        const SizedBox(height: 5),
        _journeyDivider(),
        const SizedBox(height: 3),
        Text(
          bus.distance,
          style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
        ),
      ],
    );
  }

  Widget _journeyDivider() {
    return Row(
      children: [
        const Expanded(
          child: Divider(height: 1, thickness: 1, color: Color(0xFFD8E1ED)),
        ),
        Container(
          width: 8,
          height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: const BoxDecoration(
            color: AppColors.paleBlue,
            shape: BoxShape.circle,
          ),
        ),
        const Expanded(
          child: Divider(height: 1, thickness: 1, color: Color(0xFFD8E1ED)),
        ),
      ],
    );
  }
}
