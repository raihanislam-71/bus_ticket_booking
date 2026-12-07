import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../models/payment_method.dart';

class PaymentMethodsCard extends StatelessWidget {
  const PaymentMethodsCard({
    super.key,
    required this.methods,
    required this.selectedMethod,
    required this.onSelect,
  });

  final List<PaymentMethodModel> methods;
  final PaymentMethodModel selectedMethod;
  final ValueChanged<PaymentMethodModel> onSelect;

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
          for (var i = 0; i < methods.length; i++) ...[
            _methodRow(context, methods[i]),
            if (i < methods.length - 1)
              Divider(height: 1, color: AppTheme.borderColor(context)),
          ],
        ],
      ),
    );
  }

  Widget _methodRow(BuildContext context, PaymentMethodModel method) {
    final selected = method.id == selectedMethod.id;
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
            Expanded(
              child: Text(
                method.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.titleColor(context),
                ),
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

  IconData _iconFor(PaymentMethodModel method) {
    final key = '${method.normalizedKey} ${method.name.toLowerCase()}';
    if (key.contains('bkash')) return Icons.account_balance_wallet_rounded;
    if (key.contains('nagad')) return Icons.account_balance_wallet_outlined;
    if (key.contains('rocket')) return Icons.rocket_launch_rounded;
    if (key.contains('card') || key.contains('visa') || key.contains('master')) {
      return Icons.credit_card_outlined;
    }
    if (key.contains('bank')) return Icons.account_balance_rounded;
    return Icons.payments_outlined;
  }

  Color _colorFor(BuildContext context, PaymentMethodModel method) {
    final key = '${method.normalizedKey} ${method.name.toLowerCase()}';
    if (key.contains('bkash')) return const Color(0xFFE2136E);
    if (key.contains('nagad')) return const Color(0xFFF26722);
    if (key.contains('rocket')) return const Color(0xFF8A2BE2);
    return AppTheme.iconColor(context);
  }
}
