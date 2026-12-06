import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/app_validators.dart';

/// Controller managing the Forgot Password phone input without CAPTCHA.
class ForgotPasswordController extends GetxController {
  late TextEditingController phoneController;
  late GlobalKey<FormState> formKey;

  bool isLoading = false;

  @override
  void onInit() {
    super.onInit();
    phoneController = TextEditingController();
    formKey = GlobalKey<FormState>();
  }

  String? validatePhone(String? value) => AppValidators.validateBdPhone(value);

  void clearFields() {
    phoneController.clear();
    formKey.currentState?.reset();
    update();
  }

  void sendOtp() {
    if (!(formKey.currentState?.validate() ?? false)) return;
    clearFields();
    AppSnackbar.error(
      'forgot_password'.tr,
      'Please use Change Password from Profile or contact support.',
    );
  }

  @override
  void onClose() {
    phoneController.dispose();
    super.onClose();
  }
}
