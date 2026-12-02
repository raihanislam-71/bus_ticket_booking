// ignore: deprecated_member_use
import 'package:flutter/material.dart' show ThemeMode;
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart' hide ThemeMode;

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../controllers/profile_controller.dart';

/// Shows centered theme selector dialog (System, Light, Dark).
void showThemeSelectorDialog(
  BuildContext context,
  ProfileController controller,
) {
  final bool isDark = AppTheme.isDark(context);
  final options = [
    (
      mode: ThemeMode.system,
      label: 'system_default'.tr,
      icon: Icons.brightness_auto_rounded,
    ),
    (
      mode: ThemeMode.light,
      label: 'light_mode'.tr,
      icon: Icons.light_mode_outlined,
    ),
    (
      mode: ThemeMode.dark,
      label: 'dark_mode_label'.tr,
      icon: Icons.dark_mode_outlined,
    ),
  ];

  showDialog<void>(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: isDark ? AppColors.cardDark : AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'choose_theme'.tr,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: isDark ? AppColors.textLight : AppColors.deepNavy,
                ),
              ),
              const SizedBox(height: 12),
              ...options.map((item) {
                final selected = controller.themeMode == item.mode;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    item.icon,
                    color: selected
                        ? AppColors.orange
                        : (isDark ? AppColors.paleBlue : AppColors.navy),
                  ),
                  title: Text(
                    item.label,
                    style: TextStyle(
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: isDark ? AppColors.textLight : AppColors.deepNavy,
                    ),
                  ),
                  trailing: selected
                      ? const Icon(Icons.check_circle, color: AppColors.orange)
                      : null,
                  onTap: () {
                    controller.changeThemeMode(item.mode);
                    Navigator.of(dialogContext).pop();
                  },
                );
              }),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Shows centered language selector dialog (English / Bangla).
void showLanguageSelectorDialog(
  BuildContext context,
  ProfileController controller,
) {
  final bool isDark = AppTheme.isDark(context);
  final options = [
    (locale: const Locale('en', 'US'), label: 'english'.tr),
    (locale: const Locale('bn', 'BD'), label: 'bangla'.tr),
  ];

  showDialog<void>(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: isDark ? AppColors.cardDark : AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'choose_language'.tr,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: isDark ? AppColors.textLight : AppColors.deepNavy,
                ),
              ),
              const SizedBox(height: 12),
              ...options.map((item) {
                final selected =
                    controller.locale.languageCode == item.locale.languageCode;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.language_rounded,
                    color: selected
                        ? AppColors.orange
                        : (isDark ? AppColors.paleBlue : AppColors.navy),
                  ),
                  title: Text(
                    item.label,
                    style: TextStyle(
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: isDark ? AppColors.textLight : AppColors.deepNavy,
                    ),
                  ),
                  trailing: selected
                      ? const Icon(Icons.check_circle, color: AppColors.orange)
                      : null,
                  onTap: () {
                    controller.changeLanguage(item.locale);
                    Navigator.of(dialogContext).pop();
                  },
                );
              }),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Shows centered dialog to take a photo or select one from the device.
void showPhotoSourceDialog(
  BuildContext context,
  ProfileController controller,
) {
  final bool isDark = AppTheme.isDark(context);
  final Color titleColor = isDark ? AppColors.textLight : AppColors.deepNavy;
  final Color iconColor = isDark ? AppColors.paleBlue : AppColors.navy;

  showDialog<void>(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: isDark ? AppColors.cardDark : AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'profile_photo'.tr,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.camera_alt_outlined, color: iconColor),
                title: Text(
                  'take_photo'.tr,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: titleColor,
                  ),
                ),
                onTap: () {
                  Navigator.of(dialogContext).pop();
                  controller.pickProfilePhoto(ImageSource.camera);
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.photo_library_outlined, color: iconColor),
                title: Text(
                  'choose_from_device'.tr,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: titleColor,
                  ),
                ),
                onTap: () {
                  Navigator.of(dialogContext).pop();
                  controller.pickProfilePhoto(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Shows centered logout confirmation dialog.
void showLogoutConfirmDialog(
  BuildContext context,
  ProfileController controller,
) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text('logout_title'.tr),
      content: Text('logout_confirm'.tr),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text('cancel'.tr),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.dangerRed),
          onPressed: () {
            Navigator.of(dialogContext).pop();
            controller.logout();
          },
          child: Text('yes_logout'.tr),
        ),
      ],
    ),
  );
}
