import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';

/// White card holding From, To, swap button, and Travel Date rows.
class RouteSearchCard extends StatelessWidget {
  const RouteSearchCard({
    super.key,
    required this.fromCity,
    required this.toCity,
    required this.formattedDate,
    required this.onFromTap,
    required this.onToTap,
    required this.onSwapTap,
    required this.onDateTap,
  });

  final String fromCity;
  final String toCity;
  final String formattedDate;
  final VoidCallback onFromTap;
  final VoidCallback onToTap;
  final VoidCallback onSwapTap;
  final VoidCallback onDateTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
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
              _FieldRow(
                icon: Icons.location_on_outlined,
                label: 'From',
                value: fromCity,
                onTap: onFromTap,
              ),
              const Divider(height: 1, color: Color(0xFFE9EFF7)),
              _FieldRow(
                icon: Icons.location_on_outlined,
                label: 'To',
                value: toCity,
                onTap: onToTap,
              ),
              const Divider(height: 1, color: Color(0xFFE9EFF7)),
              _FieldRow(
                icon: Icons.calendar_today_outlined,
                label: 'Travel Date',
                value: formattedDate,
                onTap: onDateTap,
              ),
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
                decoration: const BoxDecoration(
                  color: Color(0xFFEDF2FA),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.swap_vert_rounded,
                  color: AppColors.deepNavy,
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
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: AppColors.deepNavy, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepNavy,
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
