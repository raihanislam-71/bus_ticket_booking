import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/widgets/cloudinary_image.dart';
import '../models/user_profile_model.dart';

/// Displays the circular user avatar with camera badge, name, and phone number.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.profile,
    required this.onCameraTap,
    this.isUploading = false,
  });

  final UserProfileModel profile;
  final VoidCallback onCameraTap;
  final bool isUploading;

  @override
  Widget build(BuildContext context) {
    final bool isDark = AppTheme.isDark(context);
    final Color titleColor = isDark ? AppColors.textLight : AppColors.deepNavy;
    final Color mutedColor =
        isDark ? AppColors.textMutedDark : AppColors.textMuted;

    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            GestureDetector(
              onTap: onCameraTap,
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark ? AppColors.cardDark : AppColors.white,
                  border: Border.all(
                    color: isDark ? AppColors.borderDark : AppColors.paleBlue,
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.deepNavy.withValues(alpha: 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _buildAvatarContent(isDark),
                      if (isUploading)
                        Container(
                          color: AppColors.deepNavy.withValues(alpha: 0.45),
                          child: const Center(
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: InkWell(
                onTap: onCameraTap,
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.navy,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDark ? AppColors.cardDark : AppColors.white,
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.camera_alt_rounded,
                    size: 16,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          profile.name,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            color: titleColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          profile.phone,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: mutedColor,
          ),
        ),
      ],
    );
  }

  Widget _buildAvatarContent(bool isDark) {
    final path = profile.photoPath;
    if (path != null && path.isNotEmpty) {
      if (path.startsWith('http://') || path.startsWith('https://')) {
        return CloudinaryImage(
          imageUrl: path,
          useOriginal: true,
          errorWidget: _buildInitials(isDark),
        );
      }
      if (kIsWeb) {
        return Image.network(path, fit: BoxFit.cover);
      }
      final file = File(path);
      if (file.existsSync()) {
        return Image.file(file, fit: BoxFit.cover);
      }
    }
    return _buildInitials(isDark);
  }

  Widget _buildInitials(bool isDark) {
    return Center(
      child: Text(
        profile.initials,
        style: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w800,
          color: isDark ? AppColors.paleBlue : AppColors.navy,
        ),
      ),
    );
  }
}
