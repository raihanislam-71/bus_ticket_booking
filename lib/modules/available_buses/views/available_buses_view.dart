import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_theme.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/travel_date_helper.dart';
import '../../home/widgets/bus_card.dart';
import '../controllers/available_buses_controller.dart';
import '../widgets/category_filter_bar.dart';

/// Available Buses screen with navy category pills and shared BusCard list.
class AvailableBusesView extends StatelessWidget {
  const AvailableBusesView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AvailableBusesController>(
      builder: (controller) => Scaffold(
        backgroundColor: AppTheme.scaffoldBg(context),
        appBar: AppBar(
          backgroundColor: AppTheme.cardBg(context),
          surfaceTintColor: AppTheme.cardBg(context),
          elevation: 0.5,
          centerTitle: true,
          leading: IconButton(
            onPressed: Get.back,
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppTheme.titleColor(context),
              size: 20,
            ),
          ),
          title: Text(
            'available_buses'.tr,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: AppTheme.titleColor(context),
            ),
          ),
        ),
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                const SizedBox(height: 16),
                CategoryFilterBar(
                  categories: controller.categories,
                  selectedCategory: controller.selectedCategory,
                  onSelect: controller.selectCategory,
                ),
                const SizedBox(height: 16),
                Expanded(child: _buildBusList(context, controller)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBusList(
    BuildContext context,
    AvailableBusesController controller,
  ) {
    final buses = controller.filteredBuses;
    if (buses.isEmpty) {
      return Center(
        child: Text(
          'no_buses_available'.tr,
          style: AppTextStyles.bodyMuted(
            fontSize: 14,
            color: AppTheme.mutedColor(context),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      itemCount: buses.length,
      separatorBuilder: (_, _) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final bus = buses[index];
        final tripDate = bus.nextTripDate() ?? DateTime.now();
        return BusCard(
          bus: bus,
          travelDate: tripDate,
          onTap: () => Get.toNamed(
            '/bus-details',
            arguments: {
              'bus': bus,
              'travelDate': TravelDateHelper.formatStorageDate(tripDate),
            },
          ),
        );
      },
    );
  }
}
