import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/app_snackbar.dart';
import '../controllers/home_controller.dart';
import '../models/bus_model.dart';
import '../widgets/bus_section_list.dart';
import '../widgets/home_bottom_nav_bar.dart';
import '../widgets/home_hero_banner.dart';
import '../widgets/home_search_bar.dart';

/// Responsive home screen matching the Rai Bus visual design.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      builder: (controller) => Scaffold(
        backgroundColor: AppColors.scaffoldLight,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth;
            final bool isWide = width >= 600;
            final double bannerHeight = isWide ? 320 : 295;

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildBannerWithSearch(controller, bannerHeight),
                      const SizedBox(height: 22),
                      BusSectionList(
                        title: 'All Buses',
                        buses: controller.visibleBuses,
                        onSeeAllTap: () => _openAvailableBuses('All'),
                        onBusTap: _showBusInfo,
                      ),
                      const SizedBox(height: 22),
                      BusSectionList(
                        title: 'AC',
                        buses: controller.busesByCategory('AC'),
                        onSeeAllTap: () => _openAvailableBuses('AC'),
                        onBusTap: _showBusInfo,
                      ),
                      const SizedBox(height: 22),
                      BusSectionList(
                        title: 'Non AC',
                        buses: controller.busesByCategory('Non AC'),
                        onSeeAllTap: () => _openAvailableBuses('Non AC'),
                        onBusTap: _showBusInfo,
                      ),
                      const SizedBox(height: 22),
                      BusSectionList(
                        title: 'AC Sleeper',
                        buses: controller.busesByCategory('AC Sleeper'),
                        onSeeAllTap: () => _openAvailableBuses('AC Sleeper'),
                        onBusTap: _showBusInfo,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        bottomNavigationBar: HomeBottomNavBar(
          selectedIndex: controller.selectedNavIndex,
          onSelect: controller.selectNavTab,
        ),
      ),
    );
  }

  Widget _buildBannerWithSearch(
    HomeController controller,
    double bannerHeight,
  ) {
    return SizedBox(
      height: bannerHeight + 28,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          HomeHeroBanner(
            bannerHeight: bannerHeight + 20,
            onNotificationTap: () =>
                AppSnackbar.info('Notifications', 'No new notifications.'),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: bannerHeight,
            bottom: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.scaffoldLight,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 0,
            child: HomeSearchBar(
              controller: controller.searchController,
              onChanged: controller.onSearchChanged,
            ),
          ),
        ],
      ),
    );
  }

  void _showBusInfo(BusModel bus) {
    Get.toNamed('/bus-details', arguments: bus);
  }

  void _openAvailableBuses(String category) {
    Get.toNamed('/available-buses', arguments: category);
  }
}
