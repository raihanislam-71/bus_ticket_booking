import 'dart:async';

import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/app_snackbar.dart';
import '../models/verify_number_model.dart';

/// Controller managing 4-digit OTP input, focus flow, and resend countdown.
class VerifyNumberController extends GetxController {
  late final VerifyNumberModel config;
  late final List<TextEditingController> digitControllers;
  late final List<FocusNode> focusNodes;

  Timer? _countdownTimer;
  int remainingSeconds = 30;
  bool isLoading = false;
  String flow = 'register';

  @override
  void onInit() {
    super.onInit();
    String argPhone = '';
    if (Get.arguments is Map) {
      final args = Get.arguments as Map;
      argPhone = args['phone']?.toString().trim() ?? '';
      flow = args['flow']?.toString() ?? 'register';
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

  void resendCode() {
    if (remainingSeconds > 0) return;
    _startCountdown();
  }

  String get otpCode => digitControllers.map((c) => c.text).join();

  void clearOtp() {
    for (final c in digitControllers) {
      c.clear();
    }
    update();
  }

  void submitVerify() {
    if (otpCode.length < config.otpLength) {
      AppSnackbar.error('Incomplete Code', 'Please enter all ${config.otpLength} digits');
      return;
    }

    isLoading = true;
    update();
    debugPrint('Verifying OTP $otpCode for ${config.phoneNumber}');

    clearOtp();
    isLoading = false;
    update();

    if (flow == 'forgot_password') {
      Get.toNamed('/reset-password');
    } else {
      Get.offAllNamed('/login');
      AppSnackbar.success('Verified', 'Account verified! Please login.');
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
