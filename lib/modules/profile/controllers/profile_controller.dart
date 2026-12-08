import 'package:firebase_auth/firebase_auth.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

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
  bool isDeletingAccount = false;

  @override
  void onInit() {
    super.onInit();
    loadSettings();
  }

  Future<void> loadSettings() async {
    final currentUser = _authService?.currentUser;
    if (currentUser == null) {
      profile = const UserProfileModel(
        name: AppSettingsService.defaultName,
        phone: AppSettingsService.defaultPhone,
      );
      themeMode = ThemeMode.system;
      locale = const Locale('en', 'US');
      update();
      return;
    }

    await _authService?.syncProfileToLocal(currentUser.uid);
    final savedProfile = await _settingsService.getUserProfile();
    profile = UserProfileModel(
      name: savedProfile.name,
      phone: savedProfile.phone,
      photoPath: savedProfile.photoPath,
    );
    themeMode = await _settingsService.getThemeMode(uid: currentUser.uid);
    locale = await _settingsService.getLocale(uid: currentUser.uid);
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
    await _authService?.currentUser?.updateDisplayName(profile.name);
    update();
    AppSnackbar.success('success'.tr, 'profile_updated'.tr);
  }

  Future<void> changeThemeMode(ThemeMode mode) async {
    final uid = _authService?.currentUser?.uid;
    themeMode = mode;
    Get.changeThemeMode(mode);
    update();
    await _settingsService.saveThemeMode(mode, uid: uid);
    await _authService?.updateUserDocument(
      themeMode: AppSettingsService.themeModeToString(mode),
    );
    AppSnackbar.success('success'.tr, 'theme_updated'.tr);
  }

  Future<void> changeLanguage(Locale newLocale) async {
    final uid = _authService?.currentUser?.uid;
    locale = newLocale;
    Get.updateLocale(newLocale);
    update();
    await _settingsService.saveLocale(newLocale, uid: uid);
    await _authService?.updateUserDocument(
      language: AppSettingsService.localeToString(newLocale),
    );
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
    _resetLocalState();
    Get.offAllNamed('/login');
  }

  /// Deletes the current user's backend profile and Firebase Auth account.
  /// Returns `'requires_recent_login'` if password re-auth is needed.
  Future<String?> deleteAccount({String? password}) async {
    if (isDeletingAccount) return null;
    isDeletingAccount = true;
    update();
    try {
      await _authService?.deleteCurrentAccount(password: password);
      _resetLocalState();
      isDeletingAccount = false;
      update();
      Get.offAllNamed('/login');
      AppSnackbar.success('success'.tr, 'account_deleted_msg'.tr);
      return null;
    } on FirebaseAuthException catch (e) {
      isDeletingAccount = false;
      update();
      if (e.code == 'requires-recent-login') {
        return 'requires_recent_login';
      }
      AppSnackbar.error('error'.tr, e.message ?? 'delete_account_failed'.tr);
      return e.code;
    } on Exception catch (e) {
      isDeletingAccount = false;
      update();
      AppSnackbar.error('error'.tr, e.toString());
      return 'error';
    }
  }

  void _resetLocalState() {
    profile = const UserProfileModel(
      name: AppSettingsService.defaultName,
      phone: AppSettingsService.defaultPhone,
    );
    themeMode = ThemeMode.system;
    locale = const Locale('en', 'US');
    update();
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
