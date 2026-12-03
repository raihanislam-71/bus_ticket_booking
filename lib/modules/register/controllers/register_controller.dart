import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/firebase_auth_service.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/app_validators.dart';

/// Controller managing Create Account form state and Phone OTP registration.
class RegisterController extends GetxController {
  final FirebaseAuthService _authService = Get.find<FirebaseAuthService>();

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

    isLoading = true;
    update();

    final name = fullNameController.text.trim();
    final phone = phoneController.text.trim();
    final email = emailController.text.trim();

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
              'name': name,
              'email': email,
              'verificationId': verificationId,
              'resendToken': resendToken,
              'source': 'register',
            },
          );
          AppSnackbar.success('send_otp'.tr, 'otp_sent_msg'.tr);
        },
        onAutoVerified: (credential) async {
          await _authService.signInWithPhoneCredential(
            credential: credential,
            fullName: name,
            phone: phone,
            email: email,
          );
          clearFields();
          isLoading = false;
          update();
          Get.offAllNamed('/home');
          AppSnackbar.success('welcome_title'.tr, 'account_verified_msg'.tr);
        },
        onError: (message) {
          isLoading = false;
          update();
          AppSnackbar.error('auth_error'.tr, message);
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
    fullNameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
