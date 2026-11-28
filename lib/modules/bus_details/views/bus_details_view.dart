import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/bus_details_controller.dart';
import '../widgets/bus_details_hero.dart';
import '../widgets/bus_details_information.dart';

class BusDetailsView extends StatelessWidget {
  const BusDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BusDetailsController>(
      builder: (controller) => Scaffold(
        backgroundColor: AppColors.scaffoldLight,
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
                  origin: controller.origin,
                  destination: controller.destination,
                  onSeeAllReviews: controller.showAllReviews,
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: _selectSeatsButton(controller),
      ),
    );
  }

  Widget _selectSeatsButton(BusDetailsController controller) {
    return Container(
      color: AppColors.white,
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
                    backgroundColor: AppColors.navy,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: const Text(
                    'Select Seats',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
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
