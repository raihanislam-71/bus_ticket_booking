import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';

/// Single clickable row inside the profile menu card.
class ProfileMenuItem extends StatelessWidget {
  const ProfileMenuItem({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailingText,
    this.showBadge = false,
    this.isDanger = false,
  });

  final IconData icon;
  final String title;
  final String? trailingText;
  final bool showBadge;
  final bool isDanger;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isDark = AppTheme.isDark(context);
    final Color iconColor = isDanger
        ? AppColors.dangerRed
        : (isDark ? AppColors.paleBlue : AppColors.navy);
    final Color textColor = isDanger
        ? AppColors.dangerRed
        : (isDark ? AppColors.textLight : AppColors.deepNavy);
    final Color mutedColor =
        isDark ? AppColors.textMutedDark : AppColors.textMuted;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          children: [
            Icon(icon, size: 22, color: iconColor),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ),
            if (showBadge) ...[
              Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                  color: AppColors.dangerRed,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
            ],
            if (trailingText != null) ...[
              Text(
                trailingText!,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: mutedColor,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: mutedColor,
            ),
          ],
        ),
      ),
    );
  }
}
