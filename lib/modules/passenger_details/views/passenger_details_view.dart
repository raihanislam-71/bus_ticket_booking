import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../controllers/passenger_details_controller.dart';
import '../widgets/passenger_details_card.dart';

class PassengerDetailsView extends StatelessWidget {
  const PassengerDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PassengerDetailsController>(
      builder: (controller) => Scaffold(
        backgroundColor: AppTheme.scaffoldBg(context),
        appBar: AppBar(
          backgroundColor: AppTheme.scaffoldBg(context),
          surfaceTintColor: AppTheme.scaffoldBg(context),
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            onPressed: Get.back,
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppTheme.titleColor(context),
              size: 19,
            ),
          ),
          title: Text(
            'passenger_details'.tr,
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
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
              children: [
                _seatSummary(
                  context,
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
        bottomNavigationBar: _bottomBar(context, controller.proceedToPayment),
      ),
    );
  }

  Widget _seatSummary(BuildContext context, int passengerCount, String seats) {
    final bool isDark = AppTheme.isDark(context);
    final Color titleColor = AppTheme.titleColor(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : const Color(0xFFEEF2FF),
        borderRadius: BorderRadius.circular(22),
        border: isDark ? Border.all(color: AppColors.borderDark) : null,
        boxShadow: isDark
            ? null
            : [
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
            '${'total_passengers'.tr}: $passengerCount',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${'selected_seats'.tr}: $seats',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: titleColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomBar(BuildContext context, VoidCallback onProceed) {
    final bool isDark = AppTheme.isDark(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 14),
      color: AppTheme.scaffoldBg(context),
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
                  backgroundColor: isDark ? AppColors.blue : AppColors.navy,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'proceed_to_payment'.tr,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward_rounded, size: 19),
                  ],
                ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}
