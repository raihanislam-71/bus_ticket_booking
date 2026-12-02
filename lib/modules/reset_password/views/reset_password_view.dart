import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../login/widgets/login_input_field.dart';
import '../controllers/reset_password_controller.dart';

/// Responsive Create New Password screen matching the Rai Bus visual design.
class ResetPasswordView extends StatelessWidget {
  const ResetPasswordView({super.key});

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
                      child: GetBuilder<ResetPasswordController>(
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
    required ResetPasswordController controller,
    required double iconSize,
  }) {
    final Color titleColor = AppTheme.titleColor(context);
    final Color mutedColor = AppTheme.mutedColor(context);

    return Form(
      key: controller.formKey,
      child: Column(
        children: [
          Image.asset(AppAssets.lockLogo, width: iconSize, fit: BoxFit.contain),
          const SizedBox(height: 18),
          Text(
            'create_new_password'.tr,
            style: AppTextStyles.sectionTitle(fontSize: 24, color: titleColor),
          ),
          const SizedBox(height: 10),
          Text(
            'reset_subtitle'.tr,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMuted(fontSize: 14, color: mutedColor),
          ),
          const SizedBox(height: 26),
          LoginInputField(
            controller: controller.newPasswordController,
            hintText: 'new_password'.tr,
            prefixIcon: Icons.lock_outline,
            obscureText: controller.obscureNewPassword,
            validator: controller.validateNewPassword,
            suffixIcon: _visibilityButton(
              context: context,
              obscure: controller.obscureNewPassword,
              onPressed: controller.toggleNewPasswordVisibility,
            ),
          ),
          const SizedBox(height: 14),
          LoginInputField(
            controller: controller.confirmPasswordController,
            hintText: 'confirm_password'.tr,
            prefixIcon: Icons.lock_outline,
            obscureText: controller.obscureConfirmPassword,
            validator: controller.validateConfirmPassword,
            suffixIcon: _visibilityButton(
              context: context,
              obscure: controller.obscureConfirmPassword,
              onPressed: controller.toggleConfirmPasswordVisibility,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'password_hint'.tr,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMuted(fontSize: 12, color: mutedColor),
          ),
          const SizedBox(height: 22),
          _buildResetButton(context, controller),
          const SizedBox(height: 14),
          TextButton(
            onPressed: () => Get.offAllNamed('/login'),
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

  Widget _visibilityButton({
    required BuildContext context,
    required bool obscure,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(
        obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        color: AppTheme.mutedColor(context),
        size: 20,
      ),
    );
  }

  Widget _buildResetButton(
    BuildContext context,
    ResetPasswordController controller,
  ) {
    final bool isDark = AppTheme.isDark(context);
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: controller.isLoading ? null : controller.submitResetPassword,
        style: FilledButton.styleFrom(
          backgroundColor: isDark ? AppColors.blue : AppColors.deepNavy,
          foregroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        child: Text(
          'reset_password'.tr,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
