import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/services/notification_service.dart';
import '../controllers/profile_controller.dart';
import 'profile_menu_item.dart';

/// Rounded card containing essential profile actions and preferences.
class ProfileMenuCard extends StatelessWidget {
  const ProfileMenuCard({
    super.key,
    required this.controller,
    required this.onEditProfile,
    required this.onSelectTheme,
    required this.onSelectLanguage,
    required this.onHelpSupport,
    required this.onDeleteAccount,
  });

  final ProfileController controller;
  final VoidCallback onEditProfile;
  final VoidCallback onSelectTheme;
  final VoidCallback onSelectLanguage;
  final VoidCallback onHelpSupport;
  final VoidCallback onDeleteAccount;

  @override
  Widget build(BuildContext context) {
    final bool isDark = AppTheme.isDark(context);
    final Color cardColor = isDark ? AppColors.cardDark : AppColors.white;
    final Color dividerColor =
        isDark ? AppColors.borderDark : const Color(0xFFEDF2F8);

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: dividerColor),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepNavy.withValues(alpha: isDark ? 0.2 : 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          ProfileMenuItem(
            icon: Icons.person_outline_rounded,
            title: 'edit_profile'.tr,
            onTap: onEditProfile,
          ),
          Divider(height: 1, indent: 52, color: dividerColor),
          ProfileMenuItem(
            icon: Icons.lock_outline_rounded,
            title: 'change_password'.tr,
            onTap: controller.openChangePassword,
          ),
          Divider(height: 1, indent: 52, color: dividerColor),
          ProfileMenuItem(
            icon: Icons.calendar_today_outlined,
            title: 'my_bookings'.tr,
            onTap: controller.openBookings,
          ),
          Divider(height: 1, indent: 52, color: dividerColor),
          if (Get.isRegistered<NotificationService>())
            ValueListenableBuilder<bool>(
              valueListenable:
                  Get.find<NotificationService>().hasUnreadCoupons,
              builder: (_, hasBadge, _) => ProfileMenuItem(
                icon: Icons.local_offer_outlined,
                title: 'my_coupons'.tr,
                showBadge: hasBadge,
                onTap: controller.openCoupons,
              ),
            )
          else
            ProfileMenuItem(
              icon: Icons.local_offer_outlined,
              title: 'my_coupons'.tr,
              onTap: controller.openCoupons,
            ),
          Divider(height: 1, indent: 52, color: dividerColor),
          ProfileMenuItem(
            icon: Icons.dark_mode_outlined,
            title: 'dark_mode'.tr,
            trailingText: controller.themeModeLabelKey.tr,
            onTap: onSelectTheme,
          ),
          Divider(height: 1, indent: 52, color: dividerColor),
          ProfileMenuItem(
            icon: Icons.language_rounded,
            title: 'language'.tr,
            trailingText: controller.languageLabelKey.tr,
            onTap: onSelectLanguage,
          ),
          Divider(height: 1, indent: 52, color: dividerColor),
          ProfileMenuItem(
            icon: Icons.help_outline_rounded,
            title: 'help_support'.tr,
            onTap: onHelpSupport,
          ),
          Divider(height: 1, indent: 52, color: dividerColor),
          ProfileMenuItem(
            icon: Icons.delete_outline_rounded,
            title: 'delete_account'.tr,
            isDanger: true,
            onTap: onDeleteAccount,
          ),
        ],
      ),
    );
  }
}
