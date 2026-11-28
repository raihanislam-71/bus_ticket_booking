import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../models/bus_model.dart';
import 'bus_card.dart';

/// Reusable section with a header and a horizontal scrollable bus list.
class BusSectionList extends StatelessWidget {
  const BusSectionList({
    super.key,
    required this.title,
    required this.buses,
    required this.onSeeAllTap,
    required this.onBusTap,
  });

  final String title;
  final List<BusModel> buses;
  final VoidCallback onSeeAllTap;
  final ValueChanged<BusModel> onBusTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: AppTextStyles.sectionTitle(fontSize: 20)),
              InkWell(
                onTap: onSeeAllTap,
                borderRadius: BorderRadius.circular(8),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'See All',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.blue,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: AppColors.blue,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (buses.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Text(
              'No buses found.',
              style: AppTextStyles.bodyMuted(fontSize: 14),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final double cardWidth =
                  (constraints.maxWidth * 0.88).clamp(335.0, 380.0);
              return SizedBox(
                height: 190,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 6,
                  ),
                  itemCount: buses.length,
                  itemBuilder: (context, index) {
                    final bus = buses[index];
                    return Padding(
                      padding: EdgeInsets.only(
                        right: index < buses.length - 1 ? 14 : 0,
                      ),
                      child: BusCard(
                        bus: bus,
                        width: cardWidth,
                        onTap: () => onBusTap(bus),
                      ),
                    );
                  },
                ),
              );
            },
          ),
      ],
    );
  }
}
