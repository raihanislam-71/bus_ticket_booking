import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../controllers/payment_controller.dart';
import '../widgets/booking_summary_card.dart';
import '../widgets/coupon_code_card.dart';
import '../widgets/payment_methods_card.dart';

class PaymentView extends StatelessWidget {
  const PaymentView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PaymentController>(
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
            'payment'.tr,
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
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 20),
              children: [
                _sectionTitle(context, 'booking_summary'.tr),
                const SizedBox(height: 10),
                BookingSummaryCard(
                  bus: controller.bus,
                  travelDate: controller.formattedTravelDate,
                  departureTotal: controller.formatAmount(controller.subtotal),
                ),
                const SizedBox(height: 14),
                CouponCodeCard(
                  controller: controller.couponController,
                  appliedCoupon: controller.appliedCoupon,
                  discountLabel: controller.formatAmount(
                    controller.discountAmount,
                  ),
                  onApply: controller.applyCoupon,
                ),
                const SizedBox(height: 20),
                _totalAmount(context, controller),
                const SizedBox(height: 20),
                _sectionTitle(context, 'payment_method'.tr),
                const SizedBox(height: 12),
                PaymentMethodsCard(
                  methods: controller.paymentMethods,
                  selectedMethod: controller.selectedMethod,
                  isLoading: controller.isLoadingMethods,
                  onSelect: controller.selectPaymentMethod,
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: _payButton(
          context,
          isPaying: controller.isPaying,
          onPay: (controller.isPaying ||
                  controller.isLoadingMethods ||
                  controller.selectedMethod == null)
              ? null
              : controller.payNow,
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) => Text(
    title,
    style: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      color: AppTheme.titleColor(context),
    ),
  );

  Widget _totalAmount(BuildContext context, PaymentController controller) =>
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'total_amount'.tr,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: AppTheme.titleColor(context),
            ),
          ),
          const Spacer(),
          if (controller.appliedCoupon != null) ...[
            Text(
              controller.formatAmount(controller.subtotal),
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.mutedColor(context),
                decoration: TextDecoration.lineThrough,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Text(
            controller.formatAmount(controller.totalAmount),
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: AppColors.orange,
            ),
          ),
        ],
      );

  Widget _payButton(
    BuildContext context, {
    required bool isPaying,
    required VoidCallback? onPay,
  }) {
    final bool isDark = AppTheme.isDark(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 14),
      color: AppTheme.scaffoldBg(context),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: onPay,
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark ? AppColors.blue : AppColors.navy,
              foregroundColor: AppColors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          child: isPaying
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: AppColors.white,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'pay_now'.tr,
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
      ),
    );
  }
}
