import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/utils/travel_date_helper.dart';
import '../../bookings/views/bookings_view.dart';
import '../../profile/views/profile_view.dart';
import '../../search_buses/views/search_buses_view.dart';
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
    final Color bgColor = AppTheme.scaffoldBg(context);
    return GetBuilder<HomeController>(
      builder: (controller) => Scaffold(
        backgroundColor: bgColor,
        body: IndexedStack(
          index: controller.selectedNavIndex,
          children: [
            _buildHomeTab(controller, bgColor),
            SearchBusesView(
              showBottomNav: false,
              onBackTap: () => controller.selectNavTab(0),
            ),
            BookingsView(
              showBottomNav: false,
              onBackTap: () => controller.selectNavTab(0),
            ),
            ProfileView(
              showBottomNav: false,
              onBackTap: () => controller.selectNavTab(0),
            ),
          ],
        ),
        bottomNavigationBar: HomeBottomNavBar(
          selectedIndex: controller.selectedNavIndex,
          onSelect: controller.selectNavTab,
        ),
      ),
    );
  }

  Widget _buildHomeTab(HomeController controller, Color bgColor) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final bool isWide = width >= 600;
        final double bannerHeight = isWide ? 320 : 295;

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: bannerHeight + 28,
                  toolbarHeight: 62,
                  pinned: true,
                  automaticallyImplyLeading: false,
                  backgroundColor: AppColors.deepNavy,
                  surfaceTintColor: Colors.transparent,
                  elevation: 0,
                  titleSpacing: 20,
                  title: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Rai ',
                        style: AppTextStyles.brandTitle(fontSize: 24),
                      ),
                      Text(
                        'Bus',
                        style: AppTextStyles.brandTitleAccent(fontSize: 24),
                      ),
                    ],
                  ),
                  actions: [
                    Padding(
                      padding: const EdgeInsets.only(right: 20),
                      child: _NotificationBellButton(
                        onTap: () => Get.toNamed('/notifications'),
                      ),
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    collapseMode: CollapseMode.parallax,
                    background: HomeHeroBanner(bannerHeight: bannerHeight + 28),
                  ),
                  bottom: PreferredSize(
                    preferredSize: const Size.fromHeight(68),
                    child: SizedBox(
                      height: 68,
                      child: Stack(
                        children: [
                          Positioned(
                            left: 0,
                            right: 0,
                            top: 26,
                            bottom: 0,
                            child: Container(
                              decoration: BoxDecoration(
                                color: bgColor,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(24),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                            child: HomeSearchBar(
                              controller: controller.searchController,
                              onChanged: controller.onSearchChanged,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.only(top: 22, bottom: 24),
                  sliver: controller.isLoading && controller.allBuses.isEmpty
                      ? const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(child: CircularProgressIndicator()),
                        )
                      : controller.allBuses.isEmpty
                          ? SliverFillRemaining(
                              hasScrollBody: false,
                              child: Center(
                                child: Text(
                                  'no_buses_available'.tr,
                                  style: AppTextStyles.bodyMuted(
                                    fontSize: 14,
                                    color: AppTheme.mutedColor(context),
                                  ),
                                ),
                              ),
                            )
                          : SliverList.list(
                              children: [
                                BusSectionList(
                                  title: 'all_buses'.tr,
                                  buses: controller.visibleBuses,
                                  onSeeAllTap: () => _openAvailableBuses('All'),
                                  onBusTap: _showBusInfo,
                                ),
                                const SizedBox(height: 22),
                                BusSectionList(
                                  title: 'ac'.tr,
                                  buses: controller.busesByCategory('AC'),
                                  onSeeAllTap: () => _openAvailableBuses('AC'),
                                  onBusTap: _showBusInfo,
                                ),
                                const SizedBox(height: 22),
                                BusSectionList(
                                  title: 'non_ac'.tr,
                                  buses: controller.busesByCategory('Non AC'),
                                  onSeeAllTap: () =>
                                      _openAvailableBuses('Non AC'),
                                  onBusTap: _showBusInfo,
                                ),
                                const SizedBox(height: 22),
                      BusSectionList(
                        title: 'ac_sleeper'.tr,
                        buses: controller.busesByCategory('AC Sleeper'),
                        onSeeAllTap: () => _openAvailableBuses('AC Sleeper'),
                        onBusTap: _showBusInfo,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showBusInfo(BusModel bus) {
    final tripDate = bus.nextTripDate() ?? DateTime.now();
    Get.toNamed(
      '/bus-details',
      arguments: {
        'bus': bus,
        'travelDate': TravelDateHelper.formatStorageDate(tripDate),
      },
    );
  }

  void _openAvailableBuses(String category) {
    Get.toNamed('/available-buses', arguments: category);
  }
}

class _NotificationBellButton extends StatelessWidget {
  const _NotificationBellButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool hasService = Get.isRegistered<NotificationService>();
    if (!hasService) {
      return _bellBody(hasUnread: false);
    }
    return ValueListenableBuilder<bool>(
      valueListenable: Get.find<NotificationService>().hasUnread,
      builder: (_, hasUnread, _) => _bellBody(hasUnread: hasUnread),
    );
  }

  Widget _bellBody({required bool hasUnread}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: Color(0xFF10316B),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.white,
              size: 22,
            ),
          ),
          if (hasUnread)
            Positioned(
              top: 2,
              right: 2,
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: AppColors.dangerRed,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 1.5),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
