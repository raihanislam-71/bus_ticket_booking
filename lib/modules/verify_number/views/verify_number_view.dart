import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/constants/app_text_styles.dart';
import '../controllers/verify_number_controller.dart';
import '../widgets/otp_digit_box.dart';

/// Responsive OTP verification screen matching the Rai Bus visual design.
class VerifyNumberView extends StatelessWidget {
  const VerifyNumberView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBg(context),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double width = constraints.maxWidth;
          final bool isWide = width >= 600;
          final double iconSize = (isWide ? 150.0 : width * 0.36).clamp(115.0, 170.0);

          return Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Opacity(
                  opacity: 0.45,
                  child: Image.asset(
                    AppAssets.buttonLogo,
                    fit: BoxFit.fitWidth,
                    alignment: Alignment.bottomCenter,
                  ),
                ),
              ),
              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 24,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: GetBuilder<VerifyNumberController>(
                        builder: (controller) => _buildBody(
                          context: context,
                          controller: controller,
                          iconSize: iconSize,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required VerifyNumberController controller,
    required double iconSize,
  }) {
    final Color titleColor = AppTheme.titleColor(context);
    final Color mutedColor = AppTheme.mutedColor(context);

    return Column(
      children: [
        Image.asset(AppAssets.lockLogo, width: iconSize, fit: BoxFit.contain),
        const SizedBox(height: 18),
        Text(
          'verify_number'.tr,
          style: AppTextStyles.sectionTitle(fontSize: 24, color: titleColor),
        ),
        const SizedBox(height: 10),
        Text(
          'verify_subtitle'.tr,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMuted(fontSize: 14, color: mutedColor),
        ),
        const SizedBox(height: 6),
        Text(
          controller.config.phoneNumber,
          style: AppTextStyles.sectionTitle(fontSize: 16, color: titleColor),
        ),
        const SizedBox(height: 28),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(controller.config.otpLength, (index) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: OtpDigitBox(
                controller: controller.digitControllers[index],
                focusNode: controller.focusNodes[index],
                onChanged: (val) => controller.onDigitChanged(index, val),
              ),
            );
          }),
        ),
        const SizedBox(height: 26),
        Text(
          '${'resend_code_in'.tr} ${controller.formattedTimer}',
          style: AppTextStyles.bodyMuted(fontSize: 14, color: mutedColor),
        ),
        const SizedBox(height: 6),
        TextButton(
          onPressed: controller.remainingSeconds == 0 ? controller.resendCode : null,
          child: Text(
            'resend_code'.tr,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: controller.remainingSeconds == 0
                  ? titleColor
                  : mutedColor,
            ),
          ),
        ),
        const SizedBox(height: 18),
        _buildVerifyButton(context, controller),
        const SizedBox(height: 14),
        TextButton(
          onPressed: () {
            controller.clearOtp();
            Get.back();
          },
          child: Text(
            'change_phone_number'.tr,
            style: const TextStyle(
              color: AppColors.orange,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVerifyButton(
    BuildContext context,
    VerifyNumberController controller,
  ) {
    final bool isDark = AppTheme.isDark(context);
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: controller.isLoading ? null : controller.submitVerify,
        style: FilledButton.styleFrom(
          backgroundColor: isDark ? AppColors.blue : AppColors.deepNavy,
          foregroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        child: controller.isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: AppColors.white,
                ),
              )
            : Text(
                'verify'.tr,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }
}
