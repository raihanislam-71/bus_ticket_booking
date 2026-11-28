import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Passenger $passengerNumber',
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.deepNavy,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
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
              const Text(
                'Name',
                style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
              const SizedBox(height: 7),
              TextField(
                controller: passenger.nameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  hintText: 'Enter name',
                  hintStyle: const TextStyle(color: AppColors.textMuted),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFD8E4FF)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.navy),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Gender',
                style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  _genderOption(PassengerGender.male, 'Male'),
                  const SizedBox(width: 24),
                  _genderOption(PassengerGender.female, 'Female'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _genderOption(PassengerGender gender, String label) {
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
              style: const TextStyle(fontSize: 14, color: AppColors.deepNavy),
            ),
          ],
        ),
      ),
    );
  }
}
