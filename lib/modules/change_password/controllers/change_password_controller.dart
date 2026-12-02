import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/app_validators.dart';
import '../models/change_password_model.dart';

/// Controller managing Change Password form state, validation, and submission.
class ChangePasswordController extends GetxController {
  late TextEditingController currentPasswordController;
  late TextEditingController newPasswordController;
  late TextEditingController confirmPasswordController;
  late GlobalKey<FormState> formKey;

  bool obscureCurrent = true;
  bool obscureNew = true;
  bool obscureConfirm = true;
  bool isLoading = false;

  @override
  void onInit() {
    super.onInit();
    currentPasswordController = TextEditingController();
    newPasswordController = TextEditingController();
    confirmPasswordController = TextEditingController();
    formKey = GlobalKey<FormState>();
  }

  void toggleCurrentVisibility() {
    obscureCurrent = !obscureCurrent;
    update();
  }

  void toggleNewVisibility() {
    obscureNew = !obscureNew;
    update();
  }

  void toggleConfirmVisibility() {
    obscureConfirm = !obscureConfirm;
    update();
  }

  String? validateCurrentPassword(String? value) =>
      AppValidators.validatePassword(value);

  String? validateNewPassword(String? value) {
    final baseError = AppValidators.validateNewPassword(value);
    if (baseError != null) return baseError;
    if (value == currentPasswordController.text) {
      return 'err_new_password_same'.tr;
    }
    return null;
  }

  String? validateConfirmPassword(String? value) =>
      AppValidators.validateConfirmPassword(value, newPasswordController.text);

  void submitChangePassword() {
    if (!(formKey.currentState?.validate() ?? false)) return;

    isLoading = true;
    update();

    final model = ChangePasswordModel(
      currentPassword: currentPasswordController.text,
      newPassword: newPasswordController.text,
      confirmPassword: confirmPasswordController.text,
    );
    debugPrint('Change password payload: ${model.toJson()}');

    currentPasswordController.clear();
    newPasswordController.clear();
    confirmPasswordController.clear();
    obscureCurrent = true;
    obscureNew = true;
    obscureConfirm = true;
    isLoading = false;
    update();

    Get.back<void>();
    AppSnackbar.success('success'.tr, 'password_updated'.tr);
  }

  void openForgotPassword() {
    Get.toNamed('/forgot-password');
  }

  @override
  void onClose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
