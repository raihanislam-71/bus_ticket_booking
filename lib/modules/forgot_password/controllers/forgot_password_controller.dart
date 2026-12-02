import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/app_validators.dart';
import '../models/forgot_password_model.dart';

/// Controller managing the Forgot Password phone input and OTP request.
class ForgotPasswordController extends GetxController {
  late TextEditingController phoneController;
  late GlobalKey<FormState> formKey;

  bool isLoading = false;

  @override
  void onInit() {
    super.onInit();
    phoneController = TextEditingController();
    formKey = GlobalKey<FormState>();
    isLoading = false;
  }

  String? validatePhone(String? value) => AppValidators.validateBdPhone(value);

  void clearFields() {
    phoneController.clear();
    formKey.currentState?.reset();
    update();
  }

  void sendOtp() {
    if (!(formKey.currentState?.validate() ?? false)) return;

    isLoading = true;
    update();

    final model = ForgotPasswordModel(phoneNumber: phoneController.text.trim());
    debugPrint('Forgot password OTP request: ${model.toJson()}');

    clearFields();
    isLoading = false;
    update();
    Get.toNamed(
      '/verify-number',
      arguments: {'phone': model.phoneNumber, 'source': 'forgot_password'},
    );
  }

  @override
  void onClose() {
    phoneController.dispose();
    super.onClose();
  }
}
