import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/app_validators.dart';
import '../models/login_request_model.dart';

/// Controller managing login form state, validation, and actions.
class LoginController extends GetxController {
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
    obscurePassword = true;
    isLoading = false;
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

  void submitLogin() {
    if (!(formKey.currentState?.validate() ?? false)) return;

    isLoading = true;
    update();

    final request = LoginRequestModel(
      phoneNumber: phoneController.text.trim(),
      password: passwordController.text,
    );
    debugPrint('Login payload: ${request.toJson()}');

    clearFields();
    isLoading = false;
    update();

    Get.offAllNamed('/home');
    AppSnackbar.success('welcome_title'.tr, 'login_success'.tr);
  }

  @override
  void onClose() {
    phoneController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
