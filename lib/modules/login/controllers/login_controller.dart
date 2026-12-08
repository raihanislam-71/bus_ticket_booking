import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/firebase_auth_service.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/app_validators.dart';
import '../../profile/controllers/profile_controller.dart';

/// Controller managing Phone + Password login without CAPTCHA.
class LoginController extends GetxController {
  final FirebaseAuthService _authService = Get.find<FirebaseAuthService>();

  late TextEditingController phoneController;
  late TextEditingController passwordController;
  late GlobalKey<FormState> formKey;

  bool obscurePassword = true;
  bool isLoading = false;

  @override
  void onInit() {
    super.onInit();
    phoneController = TextEditingController();
    passwordController = TextEditingController();
    formKey = GlobalKey<FormState>();
  }

  void togglePasswordVisibility() {
    obscurePassword = !obscurePassword;
    update();
  }

  String? validatePhone(String? value) => AppValidators.validateBdPhone(value);
  String? validatePassword(String? value) =>
      AppValidators.validatePassword(value);

  void clearFields() {
    phoneController.clear();
    passwordController.clear();
    obscurePassword = true;
    formKey.currentState?.reset();
    update();
  }

  Future<void> submitLogin() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    isLoading = true;
    update();

    try {
      await _authService.signInWithPhonePassword(
        phone: phoneController.text.trim(),
        password: passwordController.text,
      );
      if (Get.isRegistered<ProfileController>()) {
        await Get.find<ProfileController>().loadSettings();
      }
      clearFields();
      isLoading = false;
      update();
      Get.offAllNamed('/home');
      AppSnackbar.success('welcome_title'.tr, 'login_success'.tr);
    } on FirebaseAuthException catch (e) {
      isLoading = false;
      update();
      AppSnackbar.error('auth_error'.tr, e.message ?? 'login_failed'.tr);
    } on Exception catch (e) {
      isLoading = false;
      update();
      AppSnackbar.error('auth_error'.tr, e.toString());
    }
  }

  @override
  void onClose() {
    phoneController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
