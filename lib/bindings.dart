import 'package:get/get.dart';

import 'core/services/booking_storage_service.dart';
import 'core/services/ticket_document_service.dart';
import 'modules/forgot_password/controllers/forgot_password_controller.dart';
import 'modules/login/controllers/login_controller.dart';
import 'modules/register/controllers/register_controller.dart';
import 'modules/reset_password/controllers/reset_password_controller.dart';
import 'modules/splash/controllers/splash_controller.dart';

/// Global initial bindings registered when the app starts.
class AppBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BookingStorageService>(BookingStorageService.new, fenix: true);
    Get.lazyPut<TicketDocumentService>(TicketDocumentService.new, fenix: true);
    Get.put<SplashController>(SplashController(), permanent: true);
    Get.put<LoginController>(LoginController(), permanent: true);
    Get.put<RegisterController>(RegisterController(), permanent: true);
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
