import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../controllers/login_controller.dart';
import '../widgets/login_input_field.dart';

/// Responsive login screen view matching the Rai Bus visual design.
class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldLight,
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
    required LoginController controller,
    required double logoWidth,
  }) {
    return Form(
      key: controller.formKey,
      child: Column(
        children: [
          Image.asset(AppAssets.appLogo, width: logoWidth, fit: BoxFit.contain),
          const SizedBox(height: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Rai ', style: AppTextStyles.sectionTitle(fontSize: 34)),
              Text('Bus', style: AppTextStyles.brandTitleAccent(fontSize: 34)),
            ],
          ),
          const SizedBox(height: 16),
          Text('Welcome Back!', style: AppTextStyles.sectionTitle(fontSize: 22)),
          const SizedBox(height: 6),
          Text(
            'Login to book your next journey',
            style: AppTextStyles.bodyMuted(fontSize: 14),
          ),
          const SizedBox(height: 28),
          LoginInputField(
            controller: controller.phoneController,
            hintText: 'Phone Number',
            prefixIcon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            maxLength: 11,
            validator: controller.validatePhone,
          ),
          const SizedBox(height: 14),
          LoginInputField(
            controller: controller.passwordController,
            hintText: 'Password',
            prefixIcon: Icons.lock_outline,
            obscureText: controller.obscurePassword,
            validator: controller.validatePassword,
            suffixIcon: IconButton(
              onPressed: controller.togglePasswordVisibility,
              icon: Icon(
                controller.obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: AppColors.deepNavy,
                size: 20,
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Get.toNamed('/forgot-password'),
              child: const Text(
                'Forgot Password?',
                style: TextStyle(
                  color: AppColors.deepNavy,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          _buildLoginButton(controller),
          const SizedBox(height: 18),
          Text('or continue with', style: AppTextStyles.bodyMuted(fontSize: 13)),
          const SizedBox(height: 18),
          _buildCreateAccountButton(),
        ],
      ),
    );
  }

  Widget _buildLoginButton(LoginController controller) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: controller.isLoading ? null : controller.submitLogin,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.deepNavy,
          foregroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        child: const Text(
          'Login',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _buildCreateAccountButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: () => Get.toNamed('/register'),
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.white.withValues(alpha: 0.9),
          foregroundColor: AppColors.deepNavy,
          side: BorderSide(color: AppColors.blue.withValues(alpha: 0.35)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        child: const Text(
          'Create an account',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
