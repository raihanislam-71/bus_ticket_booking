import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/app_validators.dart';
import '../models/reset_password_model.dart';

/// Controller managing Create New Password state, validation, and submission.
class ResetPasswordController extends GetxController {
  late TextEditingController newPasswordController;
  late TextEditingController confirmPasswordController;
  late GlobalKey<FormState> formKey;

  bool obscureNewPassword = true;
  bool obscureConfirmPassword = true;
  bool isLoading = false;

  @override
  void onInit() {
    super.onInit();
    newPasswordController = TextEditingController();
    confirmPasswordController = TextEditingController();
    formKey = GlobalKey<FormState>();
    obscureNewPassword = true;
    obscureConfirmPassword = true;
    isLoading = false;
  }

  void toggleNewPasswordVisibility() {
    obscureNewPassword = !obscureNewPassword;
    update();
  }

  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword = !obscureConfirmPassword;
    update();
  }

  String? validateNewPassword(String? value) =>
      AppValidators.validateNewPassword(value);

  String? validateConfirmPassword(String? value) =>
      AppValidators.validateConfirmPassword(value, newPasswordController.text);

  void clearFields() {
    newPasswordController.clear();
    confirmPasswordController.clear();
    obscureNewPassword = true;
    obscureConfirmPassword = true;
    formKey.currentState?.reset();
    update();
  }

  void submitResetPassword() {
    if (!(formKey.currentState?.validate() ?? false)) return;

    isLoading = true;
    update();

    final model = ResetPasswordModel(
      newPassword: newPasswordController.text,
      confirmPassword: confirmPasswordController.text,
    );
    debugPrint('Reset password payload: ${model.toJson()}');

    clearFields();
    isLoading = false;
    update();

    Get.offAllNamed('/login');
    AppSnackbar.success('Password Reset', 'Your password has been reset successfully. Please login.');
  }

  @override
  void onClose() {
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
