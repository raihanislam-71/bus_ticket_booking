import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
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
        backgroundColor: AppColors.scaffoldLight,
        appBar: AppBar(
          backgroundColor: AppColors.white,
          surfaceTintColor: AppColors.white,
          elevation: 0.5,
          centerTitle: true,
          leading: IconButton(
            onPressed: Get.back,
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.deepNavy,
              size: 20,
            ),
          ),
          title: const Text(
            'Available Buses',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: AppColors.deepNavy,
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
                Expanded(child: _buildBusList(controller)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBusList(AvailableBusesController controller) {
    final buses = controller.filteredBuses;
    if (buses.isEmpty) {
      return Center(
        child: Text(
          'No buses available.',
          style: AppTextStyles.bodyMuted(fontSize: 14),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      itemCount: buses.length,
      separatorBuilder: (_, _) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final bus = buses[index];
        return BusCard(
          bus: bus,
          onTap: () => Get.toNamed('/bus-details', arguments: bus),
        );
      },
    );
  }
}
