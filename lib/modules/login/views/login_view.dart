import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/constants/app_text_styles.dart';
import '../controllers/login_controller.dart';
import '../widgets/login_input_field.dart';

/// Responsive login screen view matching the Rai Bus visual design.
class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBg(context),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double width = constraints.maxWidth;
          final bool isWide = width >= 600;
          final double logoWidth = (isWide ? 180.0 : width * 0.44).clamp(130.0, 200.0);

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
                      child: GetBuilder<LoginController>(
                        builder: (controller) => _buildBody(
                          context: context,
                          controller: controller,
                          logoWidth: logoWidth,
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
    required LoginController controller,
    required double logoWidth,
  }) {
    final bool isDark = AppTheme.isDark(context);
    final Color titleColor = AppTheme.titleColor(context);
    final Color mutedColor = AppTheme.mutedColor(context);

    return Form(
      key: controller.formKey,
      child: Column(
        children: [
          Image.asset(AppAssets.appLogo, width: logoWidth, fit: BoxFit.contain),
          const SizedBox(height: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Rai ',
                style: AppTextStyles.sectionTitle(
                  fontSize: 34,
                  color: titleColor,
                ),
              ),
              Text('Bus', style: AppTextStyles.brandTitleAccent(fontSize: 34)),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'welcome_back'.tr,
            style: AppTextStyles.sectionTitle(fontSize: 22, color: titleColor),
          ),
          const SizedBox(height: 6),
          Text(
            'login_subtitle'.tr,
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
          const SizedBox(height: 14),
          LoginInputField(
            controller: controller.passwordController,
            hintText: 'password'.tr,
            prefixIcon: Icons.lock_outline,
            obscureText: controller.obscurePassword,
            validator: controller.validatePassword,
            suffixIcon: IconButton(
              onPressed: controller.togglePasswordVisibility,
              icon: Icon(
                controller.obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: mutedColor,
                size: 20,
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Get.toNamed('/forgot-password'),
              child: Text(
                'forgot_password'.tr,
                style: TextStyle(
                  color: isDark ? AppColors.paleBlue : AppColors.deepNavy,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          _buildLoginButton(context, controller),
          const SizedBox(height: 18),
          Text(
            'or_continue_with'.tr,
            style: AppTextStyles.bodyMuted(fontSize: 13, color: mutedColor),
          ),
          const SizedBox(height: 18),
          _buildCreateAccountButton(context),
        ],
      ),
    );
  }

  Widget _buildLoginButton(BuildContext context, LoginController controller) {
    final bool isDark = AppTheme.isDark(context);
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: controller.isLoading ? null : controller.submitLogin,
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
                'login'.tr,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }

  Widget _buildCreateAccountButton(BuildContext context) {
    final bool isDark = AppTheme.isDark(context);
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: () => Get.toNamed('/register'),
        style: OutlinedButton.styleFrom(
          backgroundColor: isDark
              ? AppColors.cardDark
              : AppColors.white.withValues(alpha: 0.9),
          foregroundColor: AppTheme.titleColor(context),
          side: BorderSide(
            color: isDark
                ? AppColors.borderDark
                : AppColors.blue.withValues(alpha: 0.35),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        child: Text(
          'create_an_account'.tr,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
