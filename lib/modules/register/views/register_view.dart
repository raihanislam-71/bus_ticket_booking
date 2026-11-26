import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../login/widgets/login_input_field.dart';
import '../controllers/register_controller.dart';

/// Responsive Create Account screen matching the Rai Bus visual design.
class RegisterView extends StatelessWidget {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldLight,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double width = constraints.maxWidth;
          final double height = constraints.maxHeight;
          final double topBannerHeight = (width * 0.48)
              .clamp(170.0, 220.0)
              .clamp(0.0, height * 0.32)
              .toDouble();

          return Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: topBannerHeight + 28,
                child: Image.asset(
                  AppAssets.splashBgImage,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                ),
              ),
              Positioned.fill(
                top: topBannerHeight,
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppColors.scaffoldLight,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(28),
                      topRight: Radius.circular(28),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(28),
                      topRight: Radius.circular(28),
                    ),
                    child: Stack(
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
                        Align(
                          alignment: Alignment.topCenter,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(24, 34, 24, 24),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 440),
                              child: GetBuilder<RegisterController>(
                                builder: _buildForm,
                              ),
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildForm(RegisterController controller) {
    return Form(
      key: controller.formKey,
      child: Column(
        children: [
          Text(
            'Create Account',
            style: AppTextStyles.sectionTitle(fontSize: 32),
          ),
          const SizedBox(height: 6),
          Text(
            'Join Rai Bus for a better journey',
            style: AppTextStyles.bodyMuted(fontSize: 14),
          ),
          const SizedBox(height: 22),
          LoginInputField(
            controller: controller.fullNameController,
            hintText: 'Full Name',
            prefixIcon: Icons.person_outline,
            validator: (v) => controller.validateRequired(v, 'full name'),
          ),
          const SizedBox(height: 12),
          LoginInputField(
            controller: controller.phoneController,
            hintText: 'Phone Number',
            prefixIcon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            maxLength: 11,
            validator: controller.validatePhone,
          ),
          const SizedBox(height: 12),
          LoginInputField(
            controller: controller.emailController,
            hintText: 'Email Address',
            prefixIcon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            validator: controller.validateEmail,
          ),
          const SizedBox(height: 12),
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
          const SizedBox(height: 22),
          _buildSignUpButton(controller),
          const SizedBox(height: 16),
          Text('or login now', style: AppTextStyles.bodyMuted(fontSize: 13)),
          const SizedBox(height: 14),
          _buildLoginButton(),
        ],
      ),
    );
  }

  Widget _buildSignUpButton(RegisterController controller) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: controller.isLoading ? null : controller.submitRegister,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.deepNavy,
          foregroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        child: const Text(
          'Sign Up',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _buildLoginButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: () => Get.back(),
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.white.withValues(alpha: 0.9),
          foregroundColor: AppColors.deepNavy,
          side: BorderSide(color: AppColors.blue.withValues(alpha: 0.35)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        child: const Text(
          'Login',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
