import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../models/counter_support_model.dart';

/// Card displaying a single active counter support contact.
class CounterSupportCard extends StatelessWidget {
  const CounterSupportCard({super.key, required this.counter});

  final CounterSupportModel counter;

  @override
  Widget build(BuildContext context) {
    final Color cardColor = AppTheme.cardBg(context);
    final Color titleColor = AppTheme.titleColor(context);
    final Color mutedColor = AppTheme.mutedColor(context);
    final Color borderColor = AppTheme.borderColor(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.orange.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.storefront_rounded,
                  color: AppColors.orange,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      counter.counterName.isEmpty
                          ? counter.counterId
                          : counter.counterName,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: titleColor,
                      ),
                    ),
                    if (counter.supportName.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        counter.supportName,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: mutedColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (counter.phoneNumber.isNotEmpty || counter.email.isNotEmpty) ...[
            Divider(height: 20, color: borderColor),
            if (counter.phoneNumber.isNotEmpty)
              _infoRow(
                icon: Icons.phone_outlined,
                text: counter.phoneNumber,
                titleColor: titleColor,
              ),
            if (counter.phoneNumber.isNotEmpty && counter.email.isNotEmpty)
              const SizedBox(height: 8),
            if (counter.email.isNotEmpty)
              _infoRow(
                icon: Icons.email_outlined,
                text: counter.email,
                titleColor: titleColor,
              ),
          ],
        ],
      ),
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String text,
    required Color titleColor,
  }) {
    return Row(
      children: [
        Icon(icon, color: AppColors.orange, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: titleColor,
            ),
          ),
        ),
      ],
    );
  }
}
