import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../login/widgets/login_input_field.dart';
import '../controllers/reset_password_controller.dart';

/// Responsive Create New Password screen matching the Rai Bus visual design.
class ResetPasswordView extends StatelessWidget {
  const ResetPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldLight,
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
    required ResetPasswordController controller,
    required double iconSize,
  }) {
    return Form(
      key: controller.formKey,
      child: Column(
        children: [
          Image.asset(AppAssets.lockLogo, width: iconSize, fit: BoxFit.contain),
          const SizedBox(height: 18),
          Text(
            'Create New Password',
            style: AppTextStyles.sectionTitle(fontSize: 24),
          ),
          const SizedBox(height: 10),
          Text(
            'Set a strong password to keep\nyour account secure.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMuted(fontSize: 14),
          ),
          const SizedBox(height: 26),
          LoginInputField(
            controller: controller.newPasswordController,
            hintText: 'New password',
            prefixIcon: Icons.lock_outline,
            obscureText: controller.obscureNewPassword,
            validator: controller.validateNewPassword,
            suffixIcon: _visibilityButton(
              obscure: controller.obscureNewPassword,
              onPressed: controller.toggleNewPasswordVisibility,
            ),
          ),
          const SizedBox(height: 14),
          LoginInputField(
            controller: controller.confirmPasswordController,
            hintText: 'Confirm password',
            prefixIcon: Icons.lock_outline,
            obscureText: controller.obscureConfirmPassword,
            validator: controller.validateConfirmPassword,
            suffixIcon: _visibilityButton(
              obscure: controller.obscureConfirmPassword,
              onPressed: controller.toggleConfirmPasswordVisibility,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Use at least 8 characters, including a number.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMuted(fontSize: 12),
          ),
          const SizedBox(height: 22),
          _buildResetButton(controller),
          const SizedBox(height: 14),
          TextButton(
            onPressed: () => Get.offAllNamed('/login'),
            child: const Text(
              'Back to Login',
              style: TextStyle(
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
    required bool obscure,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(
        obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        color: AppColors.deepNavy,
        size: 20,
      ),
    );
  }

  Widget _buildResetButton(ResetPasswordController controller) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: controller.isLoading ? null : controller.submitResetPassword,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.deepNavy,
          foregroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        child: const Text(
          'Reset Password',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
