import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/firebase_auth_service.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/app_validators.dart';

/// Controller managing the Forgot Password phone input and OTP request.
class ForgotPasswordController extends GetxController {
  final FirebaseAuthService _authService = Get.find<FirebaseAuthService>();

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

  Future<void> sendOtp() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    isLoading = true;
    update();

    final phone = phoneController.text.trim();
    try {
      await _authService.sendPhoneOtp(
        phone: phone,
        onCodeSent: (verificationId, resendToken) {
          clearFields();
          isLoading = false;
          update();
          Get.toNamed(
            '/verify-number',
            arguments: {
              'phone': phone,
              'verificationId': verificationId,
              'resendToken': resendToken,
              'source': 'forgot_password',
            },
          );
        },
        onAutoVerified: (credential) async {
          await _authService.signInWithPhoneCredential(
            credential: credential,
            phone: phone,
          );
          clearFields();
          isLoading = false;
          update();
          Get.offAllNamed('/home');
        },
        onError: (msg) {
          isLoading = false;
          update();
          AppSnackbar.error('auth_error'.tr, msg);
        },
      );
    } on Exception catch (e) {
      isLoading = false;
      update();
      AppSnackbar.error('auth_error'.tr, e.toString());
    }
  }

  @override
  void onClose() {
    phoneController.dispose();
    super.onClose();
  }
}
