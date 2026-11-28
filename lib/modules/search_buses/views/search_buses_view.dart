import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../home/widgets/bus_card.dart';
import '../../home/widgets/home_bottom_nav_bar.dart';
import '../controllers/search_buses_controller.dart';
import '../widgets/route_search_card.dart';
import '../widgets/trip_type_toggle.dart';

/// Search Buses screen with white AppBar, route form, and matching bus cards.
class SearchBusesView extends StatelessWidget {
  const SearchBusesView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SearchBusesController>(
      builder: (controller) => Scaffold(
        backgroundColor: AppColors.scaffoldLight,
        appBar: AppBar(
          backgroundColor: AppColors.white,
          surfaceTintColor: AppColors.white,
          elevation: 0.5,
          leading: IconButton(
            onPressed: Get.back,
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.deepNavy,
            ),
          ),
          title: const Text(
            'Search Buses',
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TripTypeToggle(
                    isRoundTrip: controller.isRoundTrip,
                    onChanged: controller.setTripType,
                  ),
                  const SizedBox(height: 18),
                  RouteSearchCard(
                    fromCity: controller.fromCity,
                    toCity: controller.toCity,
                    formattedDate: controller.formattedDate,
                    onFromTap: () => _pickCity(
                      context,
                      title: 'Select Departure City',
                      cities: controller.cities,
                      onSelected: controller.setFromCity,
                    ),
                    onToTap: () => _pickCity(
                      context,
                      title: 'Select Destination City',
                      cities: controller.cities,
                      onSelected: controller.setToCity,
                    ),
                    onSwapTap: controller.swapCities,
                    onDateTap: () => controller.pickTravelDate(context),
                  ),
                  const SizedBox(height: 18),
                  _buildSearchButton(controller),
                  const SizedBox(height: 24),
                  Text(
                    'Buses on This Route',
                    style: AppTextStyles.sectionTitle(fontSize: 19),
                  ),
                  const SizedBox(height: 14),
                  ...controller.matchingBuses.map(
                    (bus) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: BusCard(
                        bus: bus,
                        onTap: () =>
                            Get.toNamed('/bus-details', arguments: bus),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: HomeBottomNavBar(
          selectedIndex: 1,
          onSelect: controller.onBottomNavTap,
        ),
      ),
    );
  }

  Widget _buildSearchButton(SearchBusesController controller) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: controller.searchBuses,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.navy,
          foregroundColor: AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
        ),
        child: const Text(
          'Search Buses',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  void _pickCity(
    BuildContext context, {
    required String title,
    required List<String> cities,
    required ValueChanged<String> onSelected,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                title,
                style: AppTextStyles.sectionTitle(fontSize: 17),
              ),
            ),
            ...cities.map(
              (city) => ListTile(
                title: Text(city),
                onTap: () {
                  onSelected(city);
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
