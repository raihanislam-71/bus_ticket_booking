import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';

class CouponCodeCard extends StatelessWidget {
  const CouponCodeCard({
    super.key,
    required this.controller,
    required this.appliedCoupon,
    required this.discountLabel,
    required this.onApply,
  });

  final TextEditingController controller;
  final String? appliedCoupon;
  final String discountLabel;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final bool isDark = AppTheme.isDark(context);
    final Color mutedColor = AppTheme.mutedColor(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.cardBg(context),
        borderRadius: BorderRadius.circular(20),
        border: isDark ? Border.all(color: AppColors.borderDark) : null,
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppColors.deepNavy.withValues(alpha: 0.06),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.confirmation_number_outlined,
                color: AppColors.orange,
              ),
              const SizedBox(width: 8),
              Text(
                'coupon_code'.tr,
                style: TextStyle(fontSize: 14, color: mutedColor),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  textCapitalization: TextCapitalization.characters,
                  style: TextStyle(color: AppTheme.titleColor(context)),
                  decoration: InputDecoration(
                    hintText: 'enter_code'.tr,
                    hintStyle: TextStyle(color: mutedColor),
                    filled: true,
                    fillColor: AppTheme.scaffoldBg(context),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 42,
                child: ElevatedButton(
                  onPressed: onApply,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? AppColors.blue : AppColors.navy,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                  child: Text('apply'.tr),
                ),
              ),
            ],
          ),
          if (appliedCoupon != null) ...[
            const SizedBox(height: 8),
            Text(
              '$appliedCoupon ${'applied_saved'.tr} $discountLabel',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.successGreen,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
