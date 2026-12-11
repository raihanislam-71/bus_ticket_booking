import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/localization/app_translator.dart';
import '../../home/widgets/bus_card.dart';
import '../../home/widgets/home_bottom_nav_bar.dart';
import '../controllers/search_buses_controller.dart';
import '../widgets/route_search_card.dart';
import '../widgets/trip_type_toggle.dart';

/// Search Buses screen with white AppBar, route form, and matching bus cards.
class SearchBusesView extends StatelessWidget {
  const SearchBusesView({
    super.key,
    this.showBottomNav = true,
    this.onBackTap,
  });

  final bool showBottomNav;
  final VoidCallback? onBackTap;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SearchBusesController>(
      builder: (controller) => Scaffold(
        backgroundColor: AppTheme.scaffoldBg(context),
        appBar: AppBar(
          backgroundColor: AppTheme.cardBg(context),
          surfaceTintColor: AppTheme.cardBg(context),
          elevation: 0.5,
          leading: IconButton(
            onPressed: onBackTap ?? Get.back,
            icon: Icon(
              Icons.arrow_back_ios,
              size: 20,
              color: AppTheme.titleColor(context),
            ),
          ),
          title: Text(
            'search_buses_btn'.tr,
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
                    isRoundTrip: controller.isRoundTrip,
                    returnDate: controller.formattedReturnDate,
                    onFromTap: () => _pickCity(
                      context,
                      title: 'select_departure_city'.tr,
                      cities: controller.cities,
                      onSelected: controller.setFromCity,
                    ),
                    onToTap: () => _pickCity(
                      context,
                      title: 'select_destination_city'.tr,
                      cities: controller.cities,
                      onSelected: controller.setToCity,
                    ),
                    onSwapTap: controller.swapCities,
                    onDateTap: () => controller.pickTravelDate(context),
                    onReturnDateTap: () => controller.pickReturnDate(context),
                  ),
                  const SizedBox(height: 18),
                  _buildSearchButton(controller),
                  if (controller.hasSearched) ...[
                    const SizedBox(height: 24),
                    Text(
                      'buses_on_route'.tr,
                      style: AppTextStyles.sectionTitle(
                        fontSize: 19,
                        color: AppTheme.titleColor(context),
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (controller.matchingBuses.isEmpty)
                      Text(
                        'no_buses_found'.tr,
                        style: AppTextStyles.bodyMuted(
                          fontSize: 14,
                          color: AppTheme.mutedColor(context),
                        ),
                      )
                    else
                      ...controller.matchingBuses.map(
                        (bus) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: BusCard(
                            bus: bus,
                            travelDate: controller.travelDate,
                            onTap: () => Get.toNamed(
                              '/bus-details',
                              arguments: {
                                'bus': bus,
                                'travelDate': controller.selectedStorageDate,
                              },
                            ),
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: showBottomNav
            ? HomeBottomNavBar(
                selectedIndex: 1,
                onSelect: controller.onBottomNavTap,
              )
            : null,
      ),
    );
  }

  Widget _buildSearchButton(SearchBusesController controller) {
    return Builder(
      builder: (context) => SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: controller.searchBuses,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.isDark(context)
                ? AppColors.blue
                : AppColors.navy,
            foregroundColor: AppColors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(26),
            ),
          ),
          child: Text(
            'search_buses_btn'.tr,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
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
      backgroundColor: AppTheme.cardBg(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                title,
                style: AppTextStyles.sectionTitle(
                  fontSize: 17,
                  color: AppTheme.titleColor(sheetContext),
                ),
              ),
            ),
            ...cities.map(
              (city) => ListTile(
                title: Text(
                  AppTranslator.text(city),
                  style: TextStyle(color: AppTheme.titleColor(sheetContext)),
                ),
                onTap: () {
                  onSelected(city);
                  Navigator.pop(sheetContext);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
