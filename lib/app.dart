import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import 'bindings.dart';
import 'core/constants/app_theme.dart';
import 'modules/forgot_password/views/forgot_password_view.dart';
import 'modules/home/bindings/home_binding.dart';
import 'modules/home/views/home_view.dart';
import 'modules/login/views/login_view.dart';
import 'modules/register/views/register_view.dart';
import 'modules/reset_password/views/reset_password_view.dart';
import 'modules/splash/views/splash_view.dart';
import 'modules/verify_number/controllers/verify_number_controller.dart';
import 'modules/verify_number/views/verify_number_view.dart';

/// Root application widget configured with GetX routing and theme.
class BusTicketApp extends StatelessWidget {
  const BusTicketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Rai Bus',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      localizationsDelegates: const [
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      initialBinding: AppBindings(),
      initialRoute: '/splash',
      getPages: [
        GetPage(
          name: '/splash',
          page: () => const SplashView(),
        ),
        GetPage(
          name: '/login',
          page: () => const LoginView(),
        ),
        GetPage(
          name: '/register',
          page: () => const RegisterView(),
        ),
        GetPage(
          name: '/verify-number',
          page: () => const VerifyNumberView(),
          binding: BindingsBuilder(
            () => Get.lazyPut<VerifyNumberController>(
              VerifyNumberController.new,
            ),
          ),
        ),
        GetPage(
          name: '/forgot-password',
          page: () => const ForgotPasswordView(),
        ),
        GetPage(
          name: '/reset-password',
          page: () => const ResetPasswordView(),
        ),
        GetPage(
          name: '/home',
          page: () => const HomeView(),
          binding: HomeBinding(),
        ),
      ],
    );
  }
}
