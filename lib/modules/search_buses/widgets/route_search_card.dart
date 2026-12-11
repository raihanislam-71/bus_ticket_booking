import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../models/location_suggestion.dart';
import 'location_autocomplete_field.dart';

/// White card holding From, To, swap button, and Travel Date rows.
class RouteSearchCard extends StatelessWidget {
  const RouteSearchCard({
    super.key,
    required this.fromCityController,
    required this.toCityController,
    required this.formattedDate,
    required this.onFromChanged,
    required this.onToChanged,
    required this.onFromSelected,
    required this.onToSelected,
    required this.onSwapTap,
    required this.onDateTap,
    this.isRoundTrip = false,
    this.returnDate,
    this.onReturnDateTap,
  });

  final TextEditingController fromCityController;
  final TextEditingController toCityController;
  final String formattedDate;
  final ValueChanged<String> onFromChanged;
  final ValueChanged<String> onToChanged;
  final ValueChanged<LocationSuggestion> onFromSelected;
  final ValueChanged<LocationSuggestion> onToSelected;
  final VoidCallback onSwapTap;
  final VoidCallback onDateTap;
  final bool isRoundTrip;
  final String? returnDate;
  final VoidCallback? onReturnDateTap;

  @override
  Widget build(BuildContext context) {
    final bool isDark = AppTheme.isDark(context);
    final Color dividerColor = AppTheme.borderColor(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.cardBg(context),
        borderRadius: BorderRadius.circular(20),
        border: isDark ? Border.all(color: AppColors.borderDark) : null,
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppColors.deepNavy.withValues(alpha: 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Stack(
        alignment: Alignment.centerRight,
        children: [
          Column(
            children: [
              LocationAutocompleteField(
                label: 'from'.tr,
                controller: fromCityController,
                onChanged: onFromChanged,
                onSelected: onFromSelected,
              ),
              Divider(height: 1, color: dividerColor),
              LocationAutocompleteField(
                label: 'to'.tr,
                controller: toCityController,
                onChanged: onToChanged,
                onSelected: onToSelected,
              ),
              Divider(height: 1, color: dividerColor),
              _FieldRow(
                icon: Icons.calendar_today_outlined,
                label: isRoundTrip ? 'departure_date'.tr : 'travel_date'.tr,
                value: formattedDate,
                placeholder: 'select_date'.tr,
                onTap: onDateTap,
              ),
              if (isRoundTrip && returnDate != null && onReturnDateTap != null) ...[
                Divider(height: 1, color: dividerColor),
                _FieldRow(
                  icon: Icons.event_available_outlined,
                  label: 'return_date'.tr,
                  value: returnDate!,
                  placeholder: 'select_date'.tr,
                  onTap: onReturnDateTap!,
                ),
              ],
            ],
          ),
          Positioned(
            right: 4,
            top: 48,
            child: InkWell(
              onTap: onSwapTap,
              borderRadius: BorderRadius.circular(22),
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.scaffoldDark
                      : const Color(0xFFEDF2FA),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.swap_vert_rounded,
                  color: AppTheme.iconColor(context),
                  size: 22,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldRow extends StatelessWidget {
  const _FieldRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.placeholder,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final String placeholder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isEmpty = value.trim().isEmpty;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.iconColor(context), size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.mutedColor(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isEmpty ? placeholder : value,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: isEmpty ? FontWeight.w500 : FontWeight.w700,
                      color: isEmpty
                          ? AppTheme.mutedColor(context)
                          : AppTheme.titleColor(context),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
