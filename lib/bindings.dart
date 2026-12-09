import 'package:get/get.dart';

import 'core/services/app_settings_service.dart';
import 'core/services/booking_storage_service.dart';
import 'core/services/cloudinary_service.dart';
import 'core/services/firebase_auth_service.dart';
import 'core/services/firestore_service.dart';
import 'core/services/local_notification_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/secure_storage_service.dart';
import 'core/services/ticket_document_service.dart';
import 'modules/forgot_password/controllers/forgot_password_controller.dart';
import 'modules/login/controllers/login_controller.dart';
import 'modules/profile/controllers/profile_controller.dart';
import 'modules/register/controllers/register_controller.dart';
import 'modules/reset_password/controllers/reset_password_controller.dart';
import 'modules/splash/controllers/splash_controller.dart';
import 'modules/verify_number/controllers/verify_number_controller.dart';

/// Global initial bindings registered when the app starts.
class AppBindings extends Bindings {
  @override
  void dependencies() {
    _registerServices();
    _registerGlobalControllers();
  }

  void _registerServices() {
    Get.put<SecureStorageService>(SecureStorageService(), permanent: true);
    Get.put<FirebaseAuthService>(FirebaseAuthService(), permanent: true);
    Get.put<FirestoreService>(FirestoreService(), permanent: true);
    Get.put<LocalNotificationService>(
      LocalNotificationService()..init(),
      permanent: true,
    );
    Get.put<NotificationService>(NotificationService(), permanent: true);
    Get.put<BookingStorageService>(BookingStorageService(), permanent: true);
    Get.lazyPut<AppSettingsService>(AppSettingsService.new, fenix: true);
    Get.lazyPut<CloudinaryService>(CloudinaryService.new, fenix: true);
    Get.lazyPut<TicketDocumentService>(TicketDocumentService.new, fenix: true);
  }

  void _registerGlobalControllers() {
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
    Get.lazyPut<VerifyNumberController>(
      VerifyNumberController.new,
      fenix: true,
    );
    Get.lazyPut<ProfileController>(ProfileController.new, fenix: true);
  }
}
