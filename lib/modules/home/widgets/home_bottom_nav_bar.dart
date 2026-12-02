import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/services/booking_storage_service.dart';

/// Bottom navigation bar with Home, Search buses, Booking, and Profile tabs.
class HomeBottomNavBar extends StatelessWidget {
  const HomeBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  static const List<({IconData icon, String labelKey})> _items = [
    (icon: Icons.home_outlined, labelKey: 'home'),
    (icon: Icons.alt_route_rounded, labelKey: 'search_buses'),
    (icon: Icons.calendar_today_outlined, labelKey: 'booking'),
    (icon: Icons.person_outline_rounded, labelKey: 'profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final bool isDark = AppTheme.isDark(context);
    final Color barColor = isDark ? AppColors.cardDark : AppColors.white;
    final Color inactiveColor =
        isDark ? AppColors.textMutedDark : AppColors.deepNavy;

    return Container(
      decoration: BoxDecoration(
        color: barColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepNavy.withValues(alpha: isDark ? 0.25 : 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_items.length, (index) {
              final item = _items[index];
              final bool isActive = selectedIndex == index;
              final Color color =
                  isActive ? AppColors.orange : inactiveColor;

              return InkWell(
                onTap: () => onSelect(index),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _NavIconWithBadge(
                        icon: item.icon,
                        color: color,
                        badgeListenable: _badgeForIndex(index),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.labelKey.tr,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              isActive ? FontWeight.w700 : FontWeight.w500,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  ValueListenable<bool>? _badgeForIndex(int index) {
    if (index == 2 && Get.isRegistered<BookingStorageService>()) {
      return Get.find<BookingStorageService>().hasNewBooking;
    }
    return null;
  }
}

class _NavIconWithBadge extends StatelessWidget {
  const _NavIconWithBadge({
    required this.icon,
    required this.color,
    required this.badgeListenable,
  });

  final IconData icon;
  final Color color;
  final ValueListenable<bool>? badgeListenable;

  @override
  Widget build(BuildContext context) {
    if (badgeListenable == null) {
      return Icon(icon, color: color, size: 24);
    }
    return ValueListenableBuilder<bool>(
      valueListenable: badgeListenable!,
      builder: (_, showDot, _) => Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(icon, color: color, size: 24),
          if (showDot)
            Positioned(
              top: -2,
              right: -3,
              child: Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: AppColors.dangerRed,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.cardBg(context),
                    width: 1.4,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
