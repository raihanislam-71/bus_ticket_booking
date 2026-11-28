import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/passenger_details_controller.dart';
import '../widgets/passenger_details_card.dart';

class PassengerDetailsView extends StatelessWidget {
  const PassengerDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PassengerDetailsController>(
      builder: (controller) => Scaffold(
        backgroundColor: AppColors.scaffoldLight,
        appBar: AppBar(
          backgroundColor: AppColors.scaffoldLight,
          surfaceTintColor: AppColors.scaffoldLight,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            onPressed: Get.back,
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.deepNavy,
              size: 19,
            ),
          ),
          title: const Text(
            'Passenger Details',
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
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
              children: [
                _seatSummary(
                  controller.passengers.length,
                  controller.selectedSeatsLabel,
                ),
                const SizedBox(height: 12),
                ...List.generate(
                  controller.passengers.length,
                  (index) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: PassengerDetailsCard(
                      passengerNumber: index + 1,
                      passenger: controller.passengers[index],
                      onGenderSelected: (gender) =>
                          controller.setGender(index, gender),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: _bottomBar(controller.proceedToPayment),
      ),
    );
  }

  Widget _seatSummary(int passengerCount, String seats) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: BoxDecoration(
      color: const Color(0xFFEEF2FF),
      borderRadius: BorderRadius.circular(22),
      boxShadow: [
        BoxShadow(
          color: AppColors.deepNavy.withValues(alpha: 0.05),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Total Passengers: $passengerCount',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.deepNavy,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Selected Seats: $seats',
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.deepNavy,
          ),
        ),
      ],
    ),
  );

  Widget _bottomBar(VoidCallback onProceed) => Container(
    padding: const EdgeInsets.fromLTRB(22, 8, 22, 14),
    color: AppColors.scaffoldLight,
    child: SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: onProceed,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.navy,
                foregroundColor: AppColors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Proceed to Payment',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward_rounded, size: 19),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
