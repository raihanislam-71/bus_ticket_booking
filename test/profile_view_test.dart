// ignore: deprecated_member_use
import 'package:flutter/material.dart' show ThemeMode, Widget, Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart'
    show
        DefaultMaterialLocalizations,
        DefaultWidgetsLocalizations,
        FilledButton,
        Icons;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bus_ticket_booking/core/constants/app_colors.dart';
import 'package:bus_ticket_booking/core/constants/app_theme.dart';
import 'package:bus_ticket_booking/core/localization/app_translations.dart';
import 'package:bus_ticket_booking/core/localization/app_translator.dart';
import 'package:bus_ticket_booking/core/services/app_settings_service.dart';
import 'package:bus_ticket_booking/core/widgets/app_button.dart';
import 'package:bus_ticket_booking/modules/change_password/bindings/change_password_binding.dart';
import 'package:bus_ticket_booking/modules/change_password/views/change_password_view.dart';
import 'package:bus_ticket_booking/modules/profile/bindings/profile_binding.dart';
import 'package:bus_ticket_booking/modules/profile/controllers/profile_controller.dart';
import 'package:bus_ticket_booking/modules/profile/views/edit_profile_view.dart';
import 'package:bus_ticket_booking/modules/profile/views/help_support_view.dart';
import 'package:bus_ticket_booking/modules/profile/views/profile_view.dart';

void main() {
  setUp(() {
    Get.reset();
    SharedPreferences.setMockInitialValues({});
    Get.lazyPut<AppSettingsService>(AppSettingsService.new, fenix: true);
    ProfileBinding().dependencies();
  });

  Widget buildTestApp() {
    return GetMaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      localizationsDelegates: const [
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      translations: AppTranslations(),
      locale: const Locale('en', 'US'),
      fallbackLocale: const Locale('en', 'US'),
      getPages: [
        GetPage(name: '/edit-profile', page: () => const EditProfileView()),
        GetPage(
          name: '/change-password',
          page: () => const ChangePasswordView(),
          binding: ChangePasswordBinding(),
        ),
        GetPage(name: '/help-support', page: () => const HelpSupportView()),
      ],
      home: const ProfileView(),
    );
  }

  testWidgets('ProfileView displays trimmed menu with Edit Profile in list', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text('Raihan Islam'), findsOneWidget);
    expect(find.text('+880 1712 345678'), findsOneWidget);

    expect(find.text('Edit Profile'), findsOneWidget);
    expect(find.text('Change Password'), findsOneWidget);
    expect(find.text('My Bookings'), findsOneWidget);
    expect(find.text('Dark Mode'), findsOneWidget);
    expect(find.text('System'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Help & Support'), findsOneWidget);
    expect(find.text('Logout'), findsOneWidget);

    expect(find.text('My Coupons'), findsNothing);
    expect(find.text('Booking History'), findsNothing);
    expect(find.text('Saved Passengers'), findsNothing);
    expect(find.text('About Rai Bus'), findsNothing);
  });

  testWidgets('ProfileView opens centered dialogs and dedicated screens', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    // Dark Mode -> centered Dialog
    await tester.tap(find.text('Dark Mode'));
    await tester.pumpAndSettle();
    expect(find.text('Choose Theme'), findsOneWidget);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle(const Duration(seconds: 4));
    expect(find.text('Choose Theme'), findsNothing);
    expect(Get.find<ProfileController>().themeMode, ThemeMode.dark);

    // Language -> centered Dialog
    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    expect(find.text('Choose Language'), findsOneWidget);
    expect(find.text('বাংলা'), findsOneWidget);
    Get.back<void>();
    await tester.pumpAndSettle();
    expect(find.text('Choose Language'), findsNothing);

    // Edit Profile -> dedicated screen with Navy AppButton
    await tester.tap(find.text('Edit Profile'));
    await tester.pumpAndSettle();
    expect(find.byType(EditProfileView), findsOneWidget);
    expect(find.byType(AppButton), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.style?.backgroundColor?.resolve({}), AppColors.navy);

    Get.back<void>();
    await tester.pumpAndSettle();

    // Change Password -> dedicated screen
    await tester.tap(find.text('Change Password'));
    await tester.pumpAndSettle();
    expect(find.byType(ChangePasswordView), findsOneWidget);

    Get.back<void>();
    await tester.pumpAndSettle();

    // Help & Support -> dedicated screen
    await tester.ensureVisible(find.text('Help & Support'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Help & Support'));
    await tester.pumpAndSettle();
    expect(find.byType(HelpSupportView), findsOneWidget);

    Get.back<void>();
    await tester.pumpAndSettle();

    // Camera icon -> centered Profile Photo dialog
    await tester.ensureVisible(find.byIcon(Icons.camera_alt_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.camera_alt_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Profile Photo'), findsOneWidget);
    expect(find.text('Take Photo'), findsOneWidget);
    expect(find.text('Select from Device'), findsOneWidget);
  });

  test('AppSettingsService persists sign-up name and phone for Profile', () async {
    final service = Get.find<AppSettingsService>();
    await service.saveUserProfile(name: 'Karim Ahmed', phone: '01711223344');

    final controller = ProfileController();
    await controller.loadSettings();
    expect(controller.profile.name, 'Karim Ahmed');
    expect(controller.profile.phone, '01711223344');
  });

  test('AppTranslations includes English and Bangla keys', () {
    final keys = AppTranslations().keys;
    expect(keys['en_US']?['profile'], 'Profile');
    expect(keys['bn_BD']?['profile'], 'প্রোফাইল');
    expect(keys['bn_BD']?['edit_profile'], 'প্রোফাইল সম্পাদনা');
    expect(keys['bn_BD']?['my_bookings'], 'আমার বুকিং');
    expect(keys['bn_BD']?['all_buses'], 'সব বাস');
  });

  test('AppTranslator translates dynamic reviews and cities in Bangla', () {
    Get.locale = const Locale('bn', 'BD');
    expect(
      AppTranslator.text('Dhaka → Chittagong'),
      'ঢাকা → চট্টগ্রাম',
    );
    expect(
      AppTranslator.text('Comfortable seats and good service'),
      'আরামদায়ক সিট and ভালো সেবা',
    );
    Get.locale = const Locale('en', 'US');
  });
}
