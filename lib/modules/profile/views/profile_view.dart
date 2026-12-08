import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../../home/widgets/home_bottom_nav_bar.dart';
import '../controllers/profile_controller.dart';
import '../widgets/delete_account_dialog.dart';
import '../widgets/profile_dialogs.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_menu_card.dart';

/// Responsive Profile screen with account info, preferences, and logout.
class ProfileView extends StatelessWidget {
  const ProfileView({
    super.key,
    this.showBottomNav = true,
    this.onBackTap,
  });

  final bool showBottomNav;
  final VoidCallback? onBackTap;

  @override
  Widget build(BuildContext context) {
    final Color bgColor = AppTheme.scaffoldBg(context);
    final Color titleColor = AppTheme.titleColor(context);

    return GetBuilder<ProfileController>(
      builder: (controller) => Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: bgColor,
          surfaceTintColor: bgColor,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            onPressed: onBackTap ?? Get.back<void>,
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: titleColor,
              size: 20,
            ),
          ),
          title: Text(
            'profile'.tr,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: titleColor,
            ),
          ),
        ),
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Column(
                children: [
                  ProfileHeader(
                    profile: controller.profile,
                    isUploading: controller.isUploadingPhoto,
                    onCameraTap: controller.isUploadingPhoto
                        ? () {}
                        : () => showPhotoSourceDialog(context, controller),
                  ),
                  const SizedBox(height: 24),
                  ProfileMenuCard(
                    controller: controller,
                    onEditProfile: controller.openEditProfile,
                    onSelectTheme: () =>
                        showThemeSelectorDialog(context, controller),
                    onSelectLanguage: () =>
                        showLanguageSelectorDialog(context, controller),
                    onHelpSupport: controller.openHelpSupport,
                    onDeleteAccount: () =>
                        showDeleteAccountConfirmDialog(context, controller),
                  ),
                  const SizedBox(height: 28),
                  _buildLogoutButton(context, controller),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: showBottomNav
            ? HomeBottomNavBar(
                selectedIndex: 3,
                onSelect: controller.selectNavTab,
              )
            : null,
      ),
    );
  }

  Widget _buildLogoutButton(
    BuildContext context,
    ProfileController controller,
  ) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: () => showLogoutConfirmDialog(context, controller),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.dangerRed,
          foregroundColor: AppColors.white,
          minimumSize: const Size(0, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        icon: const Icon(Icons.logout_rounded, size: 20),
        label: Text('logout'.tr),
      ),
    );
  }
}
