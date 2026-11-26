import 'package:get/get.dart';

import 'modules/forgot_password/controllers/forgot_password_controller.dart';
import 'modules/login/controllers/login_controller.dart';
import 'modules/register/controllers/register_controller.dart';
import 'modules/reset_password/controllers/reset_password_controller.dart';
import 'modules/splash/controllers/splash_controller.dart';
import 'modules/verify_number/controllers/verify_number_controller.dart';

/// Global initial bindings registered when the app starts.
class AppBindings extends Bindings {
  @override
  void dependencies() {
    Get.put<SplashController>(SplashController(), permanent: true);
    Get.put<LoginController>(LoginController(), permanent: true);
    Get.put<RegisterController>(RegisterController(), permanent: true);
    Get.put<VerifyNumberController>(VerifyNumberController(), permanent: true);
    Get.put<ForgotPasswordController>(
      ForgotPasswordController(),
      permanent: true,
    );
    Get.put<ResetPasswordController>(
      ResetPasswordController(),
      permanent: true,
    );
  }
}
