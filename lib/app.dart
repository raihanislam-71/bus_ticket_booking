// ignore: deprecated_member_use
import 'package:flutter/material.dart' show ThemeMode;
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart' hide ThemeMode;

import 'bindings.dart';
import 'core/constants/app_theme.dart';
import 'core/localization/app_translations.dart';
import 'modules/available_buses/bindings/available_buses_binding.dart';
import 'modules/available_buses/views/available_buses_view.dart';
import 'modules/bookings/bindings/bookings_binding.dart';
import 'modules/bookings/views/bookings_view.dart';
import 'modules/bus_details/bindings/bus_details_binding.dart';
import 'modules/bus_details/views/bus_details_view.dart';
import 'modules/bus_reviews/bindings/bus_reviews_binding.dart';
import 'modules/bus_reviews/views/bus_reviews_view.dart';
import 'modules/bus_reviews/views/write_review_view.dart';
import 'modules/change_password/bindings/change_password_binding.dart';
import 'modules/change_password/views/change_password_view.dart';
import 'modules/e_ticket/bindings/e_ticket_binding.dart';
import 'modules/e_ticket/views/e_ticket_view.dart';
import 'modules/forgot_password/views/forgot_password_view.dart';
import 'modules/home/bindings/home_binding.dart';
import 'modules/home/views/home_view.dart';
import 'modules/home/views/notifications_view.dart';
import 'modules/login/views/login_view.dart';
import 'modules/passenger_details/bindings/passenger_details_binding.dart';
import 'modules/passenger_details/views/passenger_details_view.dart';
import 'modules/payment/bindings/payment_binding.dart';
import 'modules/payment/views/payment_view.dart';
import 'modules/profile/bindings/profile_binding.dart';
import 'modules/profile/controllers/help_support_controller.dart';
import 'modules/profile/views/coupons_view.dart';
import 'modules/profile/views/edit_profile_view.dart';
import 'modules/profile/views/help_support_view.dart';
import 'modules/profile/views/profile_view.dart';
import 'modules/register/views/register_view.dart';
import 'modules/reset_password/views/reset_password_view.dart';
import 'modules/search_buses/bindings/search_buses_binding.dart';
import 'modules/search_buses/views/search_buses_view.dart';
import 'modules/select_seats/bindings/select_seats_binding.dart';
import 'modules/select_seats/views/select_seats_view.dart';
import 'modules/splash/views/splash_view.dart';
import 'modules/verify_number/views/verify_number_view.dart';

/// Root application widget configured with GetX routing and theme.
class BusTicketApp extends StatelessWidget {
  const BusTicketApp({
    super.key,
    this.initialThemeMode = ThemeMode.system,
    this.initialLocale = const Locale('en', 'US'),
  });

  final ThemeMode initialThemeMode;
  final Locale initialLocale;

  /// Centers the entire app (including AppBar and bottom bars) within max 520px.
  static Widget mobileFrameBuilder(BuildContext context, Widget? child) {
    if (child == null) return const SizedBox.shrink();
    final mq = MediaQuery.of(context);
    final constrainedWidth = mq.size.width > 520 ? 520.0 : mq.size.width;
    return ColoredBox(
      color: AppTheme.scaffoldBg(context),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ClipRect(
            child: MediaQuery(
              data: mq.copyWith(size: Size(constrainedWidth, mq.size.height)),
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Rai Bus',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: initialThemeMode,
      translations: AppTranslations(),
      locale: initialLocale,
      fallbackLocale: const Locale('en', 'US'),
      localizationsDelegates: const [
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      initialBinding: AppBindings(),
      initialRoute: '/splash',
      builder: mobileFrameBuilder,
      getPages: [
        GetPage(name: '/splash', page: () => const SplashView()),
        GetPage(name: '/login', page: () => const LoginView()),
        GetPage(name: '/register', page: () => const RegisterView()),
        GetPage(
          name: '/verify-number',
          page: () => const VerifyNumberView(),
        ),
        GetPage(
          name: '/forgot-password',
          page: () => const ForgotPasswordView(),
        ),
        GetPage(name: '/reset-password', page: () => const ResetPasswordView()),
        GetPage(
          name: '/home',
          page: () => const HomeView(),
          binding: HomeBinding(),
        ),
        GetPage(
          name: '/notifications',
          page: () => const NotificationsView(),
        ),
        GetPage(
          name: '/search-buses',
          page: () => const SearchBusesView(),
          binding: SearchBusesBinding(),
        ),
        GetPage(
          name: '/select-seats',
          page: () => const SelectSeatsView(),
          binding: SelectSeatsBinding(),
        ),
        GetPage(
          name: '/passenger-details',
          page: () => const PassengerDetailsView(),
          binding: PassengerDetailsBinding(),
        ),
        GetPage(
          name: '/payment',
          page: () => const PaymentView(),
          binding: PaymentBinding(),
        ),
        GetPage(
          name: '/e-ticket',
          page: () => const ETicketView(),
          binding: ETicketBinding(),
        ),
        GetPage(
          name: '/bookings',
          page: () => const BookingsView(),
          binding: BookingsBinding(),
        ),
        GetPage(
          name: '/available-buses',
          page: () => const AvailableBusesView(),
          binding: AvailableBusesBinding(),
        ),
        GetPage(
          name: '/bus-details',
          page: () => const BusDetailsView(),
          binding: BusDetailsBinding(),
        ),
        GetPage(
          name: '/bus-reviews',
          page: () => const BusReviewsView(),
          binding: BusReviewsBinding(),
        ),
        GetPage(
          name: '/write-review',
          page: () => const WriteReviewView(),
        ),
        GetPage(
          name: '/profile',
          page: () => const ProfileView(),
          binding: ProfileBinding(),
        ),
        GetPage(
          name: '/edit-profile',
          page: () => const EditProfileView(),
        ),
        GetPage(
          name: '/change-password',
          page: () => const ChangePasswordView(),
          binding: ChangePasswordBinding(),
        ),
        GetPage(
          name: '/help-support',
          page: () => const HelpSupportView(),
          binding: BindingsBuilder(() {
            Get.lazyPut<HelpSupportController>(HelpSupportController.new);
          }),
        ),
        GetPage(
          name: '/coupons',
          page: () => const CouponsView(),
        ),
      ],
    );
  }
}
