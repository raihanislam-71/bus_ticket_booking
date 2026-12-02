import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../models/passenger_model.dart';

class PassengerDetailsCard extends StatelessWidget {
  const PassengerDetailsCard({
    super.key,
    required this.passengerNumber,
    required this.passenger,
    required this.onGenderSelected,
  });

  final int passengerNumber;
  final PassengerModel passenger;
  final ValueChanged<PassengerGender> onGenderSelected;

  @override
  Widget build(BuildContext context) {
    final bool isDark = AppTheme.isDark(context);
    final Color titleColor = AppTheme.titleColor(context);
    final Color mutedColor = AppTheme.mutedColor(context);
    final Color borderColor =
        isDark ? AppColors.borderDark : const Color(0xFFD8E4FF);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${'passenger'.tr} $passengerNumber',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: titleColor,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.cardBg(context),
            borderRadius: BorderRadius.circular(20),
            border: isDark ? Border.all(color: AppColors.borderDark) : null,
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: AppColors.deepNavy.withValues(alpha: 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'name_label'.tr,
                style: TextStyle(fontSize: 13, color: mutedColor),
              ),
              const SizedBox(height: 7),
              TextField(
                controller: passenger.nameController,
                textCapitalization: TextCapitalization.words,
                style: TextStyle(color: titleColor),
                decoration: InputDecoration(
                  hintText: 'enter_name'.tr,
                  hintStyle: TextStyle(color: mutedColor),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: isDark ? AppColors.paleBlue : AppColors.navy,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'gender'.tr,
                style: TextStyle(fontSize: 13, color: mutedColor),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  _genderOption(context, PassengerGender.male, 'male'.tr),
                  const SizedBox(width: 24),
                  _genderOption(context, PassengerGender.female, 'female'.tr),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _genderOption(
    BuildContext context,
    PassengerGender gender,
    String label,
  ) {
    final selected = passenger.gender == gender;
    return InkWell(
      onTap: () => onGenderSelected(gender),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.successGreen : AppColors.paleBlue,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.titleColor(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
