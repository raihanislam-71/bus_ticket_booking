// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_theme.dart';
import '../../../core/services/app_settings_service.dart';
import '../../../core/services/cloudinary_service.dart';
import '../../../core/services/firebase_auth_service.dart';
import '../../../core/utils/app_navigation.dart';
import '../../../core/utils/app_snackbar.dart';
import '../models/user_profile_model.dart';

/// Controller managing user profile, theme mode, language, and navigation.
class ProfileController extends GetxController {
  final AppSettingsService _settingsService = Get.find<AppSettingsService>();
  CloudinaryService get _cloudinaryService =>
      Get.isRegistered<CloudinaryService>()
          ? Get.find<CloudinaryService>()
          : CloudinaryService();
  FirebaseAuthService? get _authService =>
      Get.isRegistered<FirebaseAuthService>()
          ? Get.find<FirebaseAuthService>()
          : null;

  UserProfileModel profile = const UserProfileModel(
    name: AppSettingsService.defaultName,
    phone: AppSettingsService.defaultPhone,
  );
  ThemeMode themeMode = ThemeMode.system;
  Locale locale = const Locale('en', 'US');
  bool isUploadingPhoto = false;

  @override
  void onInit() {
    super.onInit();
    loadSettings();
  }

  Future<void> loadSettings() async {
    final currentUser = _authService?.currentUser;
    if (currentUser != null) {
      await _authService?.syncProfileToLocal(currentUser.uid);
    }
    final savedProfile = await _settingsService.getUserProfile();
    profile = UserProfileModel(
      name: savedProfile.name,
      phone: savedProfile.phone,
      photoPath: savedProfile.photoPath,
    );
    themeMode = await _settingsService.getThemeMode();
    locale = await _settingsService.getLocale();
    update();
  }

  Future<void> pickProfilePhoto(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 75,
      );
      if (picked == null) return;

      isUploadingPhoto = true;
      update();

      final imageUrl = await _cloudinaryService.uploadImage(picked);
      profile = profile.copyWith(photoPath: imageUrl);
      await _settingsService.saveUserPhoto(imageUrl);
      await _authService?.updateUserDocument(photoUrl: imageUrl);
      AppSnackbar.success('success'.tr, 'photo_updated'.tr);
    } on Exception {
      AppSnackbar.error('profile_photo'.tr, 'photo_pick_failed'.tr);
    } finally {
      isUploadingPhoto = false;
      update();
    }
  }

  String get themeModeLabelKey {
    return switch (themeMode) {
      ThemeMode.system => 'system_default',
      ThemeMode.light => 'light_mode',
      ThemeMode.dark => 'dark_mode_label',
    };
  }

  String get languageLabelKey {
    return locale.languageCode == 'bn' ? 'bangla' : 'english';
  }

  Future<void> updateUserProfile({
    required String name,
    required String phone,
  }) async {
    profile = profile.copyWith(name: name.trim(), phone: phone.trim());
    await _settingsService.saveUserProfile(
      name: profile.name,
      phone: profile.phone,
    );
    await _authService?.updateUserDocument(
      name: profile.name,
      phone: profile.phone,
    );
    update();
    AppSnackbar.success('success'.tr, 'profile_updated'.tr);
  }

  Future<void> changeThemeMode(ThemeMode mode) async {
    themeMode = mode;
    Get.changeThemeMode(mode);
    if (mode == ThemeMode.dark) {
      Get.changeTheme(AppTheme.darkTheme);
    } else if (mode == ThemeMode.light) {
      Get.changeTheme(AppTheme.lightTheme);
    }
    update();
    await _settingsService.saveThemeMode(mode);
    AppSnackbar.success('success'.tr, 'theme_updated'.tr);
  }

  Future<void> changeLanguage(Locale newLocale) async {
    locale = newLocale;
    Get.updateLocale(newLocale);
    update();
    await _settingsService.saveLocale(newLocale);
    AppSnackbar.success('success'.tr, 'language_updated'.tr);
  }

  void openEditProfile() {
    Get.toNamed('/edit-profile');
  }

  void openChangePassword() {
    Get.toNamed('/change-password');
  }

  void openBookings() {
    Get.toNamed('/bookings');
  }

  void openCoupons() {
    Get.toNamed('/coupons');
  }

  void openHelpSupport() {
    Get.toNamed('/help-support');
  }

  Future<void> logout() async {
    await _authService?.signOut();
    Get.offAllNamed('/login');
  }

  void selectNavTab(int index) {
    if (index == 0) {
      AppNavigation.backToHome();
    } else if (index == 1) {
      Get.toNamed('/search-buses');
    } else if (index == 2) {
      Get.toNamed('/bookings');
    }
  }
}
