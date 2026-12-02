import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../models/payment_method.dart';

class PaymentMethodsCard extends StatelessWidget {
  const PaymentMethodsCard({
    super.key,
    required this.selectedMethod,
    required this.onSelect,
  });

  final PaymentMethod selectedMethod;
  final ValueChanged<PaymentMethod> onSelect;

  @override
  Widget build(BuildContext context) {
    final bool isDark = AppTheme.isDark(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppTheme.cardBg(context),
        borderRadius: BorderRadius.circular(20),
        border: isDark ? Border.all(color: AppColors.borderDark) : null,
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppColors.deepNavy.withValues(alpha: 0.06),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final method in PaymentMethod.values) ...[
            _methodRow(context, method),
            if (method != PaymentMethod.values.last)
              Divider(height: 1, color: AppTheme.borderColor(context)),
          ],
        ],
      ),
    );
  }

  Widget _methodRow(BuildContext context, PaymentMethod method) {
    final selected = method == selectedMethod;
    return InkWell(
      onTap: () => onSelect(method),
      child: SizedBox(
        height: 50,
        child: Row(
          children: [
            _radio(context, selected),
            const SizedBox(width: 14),
            Icon(_iconFor(method), color: _colorFor(context, method), size: 25),
            const SizedBox(width: 16),
            Text(
              _labelFor(method),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppTheme.titleColor(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _radio(BuildContext context, bool selected) => Container(
    width: 16,
    height: 16,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(
        color: selected ? AppTheme.iconColor(context) : AppColors.paleBlue,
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
  );

  String _labelFor(PaymentMethod method) => switch (method) {
    PaymentMethod.bkash => 'bkash'.tr,
    PaymentMethod.nagad => 'nagad'.tr,
    PaymentMethod.rocket => 'rocket'.tr,
    PaymentMethod.card => 'card_payment'.tr,
  };

  IconData _iconFor(PaymentMethod method) => switch (method) {
    PaymentMethod.bkash => Icons.account_balance_wallet_rounded,
    PaymentMethod.nagad => Icons.account_balance_wallet_outlined,
    PaymentMethod.rocket => Icons.rocket_launch_rounded,
    PaymentMethod.card => Icons.credit_card_outlined,
  };

  Color _colorFor(BuildContext context, PaymentMethod method) => switch (method) {
    PaymentMethod.bkash => const Color(0xFFE2136E),
    PaymentMethod.nagad => const Color(0xFFF26722),
    PaymentMethod.rocket => const Color(0xFF8A2BE2),
    PaymentMethod.card => AppTheme.iconColor(context),
  };
}
