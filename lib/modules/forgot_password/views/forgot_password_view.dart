import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../login/widgets/login_input_field.dart';
import '../controllers/forgot_password_controller.dart';

/// Responsive Forgot Password screen matching the Rai Bus visual design.
class ForgotPasswordView extends StatelessWidget {
  const ForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBg(context),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double width = constraints.maxWidth;
          final bool isWide = width >= 600;
          final double imageWidth = (isWide ? 220.0 : width * 0.54).clamp(160.0, 250.0);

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
                      child: GetBuilder<ForgotPasswordController>(
                        builder: (controller) => _buildBody(
                          context: context,
                          controller: controller,
                          imageWidth: imageWidth,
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
    required ForgotPasswordController controller,
    required double imageWidth,
  }) {
    final Color titleColor = AppTheme.titleColor(context);
    final Color mutedColor = AppTheme.mutedColor(context);

    return Form(
      key: controller.formKey,
      child: Column(
        children: [
          Image.asset(
            AppAssets.updatePassLogo,
            width: imageWidth,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 18),
          Text(
            'forgot_password'.tr,
            style: AppTextStyles.sectionTitle(fontSize: 24, color: titleColor),
          ),
          const SizedBox(height: 10),
          Text(
            'forgot_subtitle'.tr,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMuted(fontSize: 14, color: mutedColor),
          ),
          const SizedBox(height: 28),
          LoginInputField(
            controller: controller.phoneController,
            hintText: 'phone_number'.tr,
            prefixIcon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            maxLength: 11,
            validator: controller.validatePhone,
          ),
          const SizedBox(height: 24),
          _buildSendOtpButton(context, controller),
          const SizedBox(height: 14),
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'back_to_login'.tr,
              style: const TextStyle(
                color: AppColors.orange,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSendOtpButton(
    BuildContext context,
    ForgotPasswordController controller,
  ) {
    final bool isDark = AppTheme.isDark(context);
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: controller.isLoading ? null : controller.sendOtp,
        style: FilledButton.styleFrom(
          backgroundColor: isDark ? AppColors.blue : AppColors.deepNavy,
          foregroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        child: Text(
          'send_otp'.tr,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
