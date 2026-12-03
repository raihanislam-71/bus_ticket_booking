import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/firebase_auth_service.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/app_validators.dart';

/// Controller managing Change Password form state, validation, and submission.
class ChangePasswordController extends GetxController {
  final FirebaseAuthService _authService = Get.find<FirebaseAuthService>();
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

  Future<void> submitChangePassword() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    isLoading = true;
    update();

    try {
      await _authService.changePassword(
        currentPassword: currentPasswordController.text,
        newPassword: newPasswordController.text,
      );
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
    } on FirebaseAuthException catch (e) {
      isLoading = false;
      update();
      AppSnackbar.error('auth_error'.tr, e.message ?? 'error'.tr);
    } on Exception catch (e) {
      isLoading = false;
      update();
      AppSnackbar.error('auth_error'.tr, e.toString());
    }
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
