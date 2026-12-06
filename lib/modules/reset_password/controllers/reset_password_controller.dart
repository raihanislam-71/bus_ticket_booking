import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/firebase_auth_service.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/app_validators.dart';

/// Controller managing Create New Password state, validation, and submission.
class ResetPasswordController extends GetxController {
  final FirebaseAuthService _authService = Get.find<FirebaseAuthService>();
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

  Future<void> submitResetPassword() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    isLoading = true;
    update();

    try {
      await _authService.updatePassword(newPasswordController.text);
      clearFields();
      isLoading = false;
      update();
      await _authService.signOut();
      Get.offAllNamed('/login');
      AppSnackbar.success('password_reset_title'.tr, 'password_reset_msg'.tr);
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

  @override
  void onClose() {
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
