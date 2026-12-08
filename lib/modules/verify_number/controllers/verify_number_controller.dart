import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/firebase_auth_service.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../register/controllers/register_controller.dart';
import '../models/verify_number_model.dart';

/// Controller managing 6-digit Firebase Phone OTP input and verification.
class VerifyNumberController extends GetxController {
  final FirebaseAuthService _authService = Get.find<FirebaseAuthService>();

  late final VerifyNumberModel config;
  late final List<TextEditingController> digitControllers;
  late final List<FocusNode> focusNodes;

  Timer? _countdownTimer;
  int remainingSeconds = 60;
  bool isLoading = false;
  String source = 'login';
  String verificationId = '';
  int? resendToken;
  String? fullName;
  String? email;
  String? password;

  @override
  void onInit() {
    super.onInit();
    String argPhone = '';
    if (Get.arguments is Map) {
      final args = Get.arguments as Map;
      argPhone = args['phone']?.toString().trim() ?? '';
      source = args['source']?.toString().trim() ?? 'login';
      verificationId = args['verificationId']?.toString().trim() ?? '';
      resendToken = args['resendToken'] as int?;
      fullName = args['name']?.toString().trim();
      email = args['email']?.toString().trim();
      password = args['password']?.toString();
    } else if (Get.arguments is String) {
      argPhone = (Get.arguments as String).trim();
    }

    config = VerifyNumberModel(phoneNumber: argPhone);
    digitControllers = List.generate(
      config.otpLength,
      (_) => TextEditingController(),
    );
    focusNodes = List.generate(config.otpLength, (_) => FocusNode());
    _startCountdown();
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    remainingSeconds = config.resendDurationSeconds;
    update();

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds <= 1) {
        remainingSeconds = 0;
        timer.cancel();
      } else {
        remainingSeconds--;
      }
      update();
    });
  }

  String get formattedTimer {
    final String sec = remainingSeconds.toString().padLeft(2, '0');
    return '00:$sec';
  }

  void onDigitChanged(int index, String value) {
    if (value.isNotEmpty && index < config.otpLength - 1) {
      focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      focusNodes[index - 1].requestFocus();
    }
    update();
  }

  Future<void> resendCode() async {
    if (remainingSeconds > 0 || config.phoneNumber.isEmpty) return;
    _startCountdown();
    if (source == 'register') {
      AppSnackbar.success('send_otp'.tr, 'otp_sent_msg'.tr);
      return;
    }
    await _authService.sendPhoneOtp(
      phone: config.phoneNumber,
      resendToken: resendToken,
      onCodeSent: (newId, newToken) {
        verificationId = newId;
        resendToken = newToken;
        AppSnackbar.success('send_otp'.tr, 'otp_sent_msg'.tr);
      },
      onAutoVerified: (credential) async {
        await _authService.signInWithPhoneCredential(
          credential: credential,
          fullName: fullName,
          phone: config.phoneNumber,
        );
        Get.offAllNamed('/home');
      },
      onError: (msg) => AppSnackbar.error('auth_error'.tr, msg),
    );
  }

  String get otpCode => digitControllers.map((c) => c.text).join();

  void clearOtp() {
    for (final c in digitControllers) {
      c.clear();
    }
    update();
  }

  Future<void> submitVerify() async {
    if (otpCode.length < config.otpLength) {
      AppSnackbar.error(
        'incomplete_code'.tr,
        'enter_all_digits'.trParams({'count': '${config.otpLength}'}),
      );
      return;
    }
    if (source == 'register') {
      await _submitRegisterOtp();
      return;
    }
    if (verificationId.isEmpty) {
      AppSnackbar.error('auth_error'.tr, 'resend_code'.tr);
      return;
    }

    isLoading = true;
    update();

    try {
      await _authService.verifyOtpAndSignIn(
        verificationId: verificationId,
        smsCode: otpCode,
        fullName: fullName,
        phone: config.phoneNumber,
        email: email,
        password: password,
      );
      clearOtp();
      isLoading = false;
      update();

      if (source == 'forgot_password') {
        Get.toNamed('/reset-password');
        return;
      }
      Get.offAllNamed('/home');
      AppSnackbar.success('welcome_title'.tr, 'login_success'.tr);
    } on FirebaseAuthException catch (e) {
      isLoading = false;
      update();
      AppSnackbar.error('auth_error'.tr, e.message ?? 'Invalid OTP');
    } on Exception catch (e) {
      isLoading = false;
      update();
      AppSnackbar.error('auth_error'.tr, e.toString());
    }
  }

  Future<void> _submitRegisterOtp() async {
    if (otpCode != VerifyNumberModel.dummyOtp) {
      AppSnackbar.error('auth_error'.tr, 'Invalid OTP');
      return;
    }

    isLoading = true;
    update();

    try {
      await _authService.registerWithPhonePassword(
        name: fullName ?? '',
        phone: config.phoneNumber,
        email: email ?? '',
        password: password ?? '',
      );
      await _authService.signOut();
      clearOtp();
      if (Get.isRegistered<RegisterController>()) {
        Get.find<RegisterController>().clearFields();
      }
      isLoading = false;
      update();
      Get.offAllNamed('/login');
      AppSnackbar.success('account_verified'.tr, 'account_verified_msg'.tr);
    } on FirebaseAuthException catch (e) {
      isLoading = false;
      update();
      AppSnackbar.error('auth_error'.tr, e.message ?? 'register_failed'.tr);
    } on Exception catch (e) {
      isLoading = false;
      update();
      AppSnackbar.error('auth_error'.tr, e.toString());
    }
  }

  @override
  void onClose() {
    _countdownTimer?.cancel();
    for (final c in digitControllers) {
      c.dispose();
    }
    for (final f in focusNodes) {
      f.dispose();
    }
    super.onClose();
  }
}
