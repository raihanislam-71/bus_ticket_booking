import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/app_settings_service.dart';
import '../../../core/utils/app_validators.dart';
import '../models/register_request_model.dart';

/// Controller managing Create Account form state, validation, and actions.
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
    obscurePassword = true;
    isLoading = false;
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

  void submitRegister() {
    if (!(formKey.currentState?.validate() ?? false)) return;

    isLoading = true;
    update();

    final request = RegisterRequestModel(
      fullName: fullNameController.text.trim(),
      phoneNumber: phoneController.text.trim(),
      email: emailController.text.trim(),
      password: passwordController.text,
    );
    debugPrint('Register payload: ${request.toJson()}');

    if (Get.isRegistered<AppSettingsService>()) {
      Get.find<AppSettingsService>().saveUserProfile(
        name: request.fullName,
        phone: request.phoneNumber,
      );
    }

    clearFields();
    isLoading = false;
    update();
    Get.toNamed(
      '/verify-number',
      arguments: {'phone': request.phoneNumber, 'source': 'register'},
    );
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
