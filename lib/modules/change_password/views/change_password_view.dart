import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../controllers/change_password_controller.dart';

/// Responsive Change Password screen accessed from the Profile menu.
class ChangePasswordView extends StatelessWidget {
  const ChangePasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDark = AppTheme.isDark(context);
    final Color bgColor = AppTheme.scaffoldBg(context);
    final Color cardColor = AppTheme.cardBg(context);
    final Color titleColor = AppTheme.titleColor(context);
    final Color borderColor = AppTheme.borderColor(context);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        surfaceTintColor: bgColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: Get.back<void>,
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: titleColor,
            size: 20,
          ),
        ),
        title: Text(
          'change_password'.tr,
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: titleColor,
          ),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: GetBuilder<ChangePasswordController>(
              builder: (controller) => Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderColor),
                ),
                child: Form(
                  key: controller.formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _PasswordField(
                        controller: controller.currentPasswordController,
                        label: 'current_password'.tr,
                        obscureText: controller.obscureCurrent,
                        onToggle: controller.toggleCurrentVisibility,
                        validator: controller.validateCurrentPassword,
                        textColor: titleColor,
                      ),
                      const SizedBox(height: 16),
                      _PasswordField(
                        controller: controller.newPasswordController,
                        label: 'new_password'.tr,
                        obscureText: controller.obscureNew,
                        onToggle: controller.toggleNewVisibility,
                        validator: controller.validateNewPassword,
                        textColor: titleColor,
                      ),
                      const SizedBox(height: 16),
                      _PasswordField(
                        controller: controller.confirmPasswordController,
                        label: 'confirm_password'.tr,
                        obscureText: controller.obscureConfirm,
                        onToggle: controller.toggleConfirmVisibility,
                        validator: controller.validateConfirmPassword,
                        textColor: titleColor,
                      ),
                      const SizedBox(height: 24),
                      AppButton(
                        label: 'update_password'.tr,
                        onPressed: controller.isLoading
                            ? null
                            : controller.submitChangePassword,
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: TextButton(
                          onPressed: controller.openForgotPassword,
                          child: Text(
                            'forgot_current_password'.tr,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? AppColors.paleBlue
                                  : AppColors.navy,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PasswordField extends StatelessWidget {
  const _PasswordField({
    required this.controller,
    required this.label,
    required this.obscureText,
    required this.onToggle,
    required this.validator,
    required this.textColor,
  });

  final TextEditingController controller;
  final String label;
  final bool obscureText;
  final VoidCallback onToggle;
  final FormFieldValidator<String> validator;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final bool isDark = AppTheme.isDark(context);
    final Color mutedColor = AppTheme.mutedColor(context);
    final Color errorColor =
        isDark ? const Color(0xFFFF7B7B) : AppColors.dangerRed;
    final BorderSide defaultBorderSide = BorderSide(
      color: isDark ? AppColors.borderDark : const Color(0xFFD8E4FF),
      width: 1,
    );

    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      style: TextStyle(color: textColor, fontSize: 15, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        filled: true,
        fillColor: AppTheme.scaffoldBg(context),
        hintText: label,
        hintStyle: TextStyle(color: mutedColor, fontSize: 15),
        prefixIcon: Icon(
          Icons.lock_outline_rounded,
          color: textColor,
          size: 22,
        ),
        suffixIcon: IconButton(
          onPressed: onToggle,
          icon: Icon(
            obscureText
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            color: mutedColor,
            size: 20,
          ),
        ),
        errorStyle: TextStyle(
          color: errorColor,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: defaultBorderSide,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: defaultBorderSide,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: isDark ? AppColors.paleBlue : AppColors.blue,
            width: 1.4,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: errorColor, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: errorColor, width: 1.4),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
      ),
      validator: validator,
    );
  }
}
