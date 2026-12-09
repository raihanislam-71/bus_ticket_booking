import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../controllers/bus_details_controller.dart';
import '../widgets/bus_details_hero.dart';
import '../widgets/bus_details_information.dart';

class BusDetailsView extends StatelessWidget {
  const BusDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BusDetailsController>(
      builder: (controller) => Scaffold(
        backgroundColor: AppTheme.scaffoldBg(context),
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                BusDetailsHero(
                  imagePath: controller.bus.imagePath,
                  onBack: Get.back,
                ),
                BusDetailsInformation(
                  bus: controller.bus,
                  travelDateLabel: controller.formattedTravelDate,
                  rating: controller.displayRating,
                  reviewsLabel: controller.displayReviewsLabel,
                  origin: controller.origin,
                  destination: controller.destination,
                  onSeeAllReviews: controller.showAllReviews,
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: _selectSeatsButton(context, controller),
      ),
    );
  }

  Widget _selectSeatsButton(
    BuildContext context,
    BusDetailsController controller,
  ) {
    final bool isDark = AppTheme.isDark(context);
    return Container(
      color: AppTheme.cardBg(context),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: controller.selectSeats,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? AppColors.blue : AppColors.navy,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: Text(
                    'select_seats'.tr,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
