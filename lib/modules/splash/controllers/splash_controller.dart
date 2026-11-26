import 'dart:async';

import 'package:get/get.dart';

import '../models/splash_model.dart';

/// Controller managing the splash screen loading progress and lifecycle.
class SplashController extends GetxController {
  final SplashModel splashData = SplashModel.defaultConfig;

  double progress = 0.0;
  Timer? _progressTimer;

  @override
  void onInit() {
    super.onInit();
    _startProgress();
  }

  void _startProgress() {
    const int totalSteps = 60;
    final int stepMs = (splashData.durationSeconds * 1000) ~/ totalSteps;
    int currentStep = 0;

    _progressTimer = Timer.periodic(Duration(milliseconds: stepMs), (timer) {
      currentStep++;
      progress = (currentStep / totalSteps).clamp(0.0, 1.0);
      update();

      if (currentStep >= totalSteps) {
        timer.cancel();
        Get.offAllNamed('/login');
      }
    });
  }

  @override
  void onClose() {
    _progressTimer?.cancel();
    super.onClose();
  }
}
