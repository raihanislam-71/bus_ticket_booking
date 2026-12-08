import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/app_validators.dart';

/// Controller managing Create Account form state and registration without CAPTCHA.
class RegisterController extends GetxController {

  late TextEditingController fullNameController;
  late TextEditingController phoneController;
  late TextEditingController emailController;
  late TextEditingController passwordController;
  late GlobalKey<FormState> formKey;

  bool obscurePassword = true;
  bool isLoading = false;

  @override
  void onInit() {
    super.onInit();
    fullNameController = TextEditingController();
    phoneController = TextEditingController();
    emailController = TextEditingController();
    passwordController = TextEditingController();
    formKey = GlobalKey<FormState>();
  }

  void togglePasswordVisibility() {
    obscurePassword = !obscurePassword;
    update();
  }

  String? validateRequired(String? value, String label) =>
      AppValidators.validateRequired(value, label);
  String? validateEmail(String? value) => AppValidators.validateEmail(value);
  String? validatePhone(String? value) => AppValidators.validateBdPhone(value);
  String? validatePassword(String? value) =>
      AppValidators.validatePassword(value);

  void clearFields() {
    fullNameController.clear();
    phoneController.clear();
    emailController.clear();
    passwordController.clear();
    obscurePassword = true;
    formKey.currentState?.reset();
    update();
  }

  Future<void> submitRegister() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    Get.toNamed(
      '/verify-number',
      arguments: {
        'source': 'register',
        'name': fullNameController.text.trim(),
        'phone': phoneController.text.trim(),
        'email': emailController.text.trim(),
        'password': passwordController.text,
      },
    );
    AppSnackbar.success('send_otp'.tr, 'otp_sent_msg'.tr);
  }

  @override
  void onClose() {
    fullNameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
