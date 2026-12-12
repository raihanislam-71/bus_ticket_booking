import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_theme.dart';
import '../models/payment_method.dart';

class PaymentMethodsCard extends StatelessWidget {
  const PaymentMethodsCard({
    super.key,
    required this.methods,
    required this.selectedMethod,
    required this.onSelect,
    this.isLoading = false,
  });

  final List<PaymentMethodModel> methods;
  final PaymentMethodModel? selectedMethod;
  final ValueChanged<PaymentMethodModel> onSelect;
  final bool isLoading;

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
      child: isLoading
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.2),
                ),
              ),
            )
          : methods.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Center(
                child: Text(
                  'No payment methods available right now.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.mutedColor(context),
                  ),
                ),
              ),
            )
          : Column(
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
    final selected = method.id == selectedMethod?.id;
    return InkWell(
      onTap: () => onSelect(method),
      child: SizedBox(
        height: 50,
        child: Row(
          children: [
            _radio(context, selected),
            const SizedBox(width: 14),
            _methodIcon(context, method),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    method.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.titleColor(context),
                    ),
                  ),
                  if (method.provider.isNotEmpty)
                    Text(
                      method.provider,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppTheme.mutedColor(context),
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

  Widget _methodIcon(BuildContext context, PaymentMethodModel method) {
    final asset = _logoAssetFor(method);
    if (asset == null) {
      return Icon(
        _iconFor(method),
        color: AppTheme.iconColor(context),
        size: 25,
      );
    }

    if (asset.endsWith('.svg')) {
      return SvgPicture.asset(asset, width: 25, height: 25);
    }
    return Image.asset(asset, width: 25, height: 25, fit: BoxFit.contain);
  }

  String? _logoAssetFor(PaymentMethodModel method) {
    final key = '${method.normalizedKey} ${method.name.toLowerCase()}';
    if (key.contains('bkash')) return AppAssets.bkashPaymentLogo;
    if (key.contains('nagad')) return AppAssets.nagadPaymentLogo;
    if (key.contains('rocket')) return AppAssets.rocketPaymentLogo;
    if (key.contains('upay')) return AppAssets.upayPaymentLogo;
    return null;
  }

  IconData _iconFor(PaymentMethodModel method) {
    final key = '${method.normalizedKey} ${method.name.toLowerCase()}';
    if (key.contains('card') ||
        key.contains('visa') ||
        key.contains('master')) {
      return Icons.credit_card_outlined;
    }
    if (key.contains('bank') || key.contains('dbbl') || key.contains('nexus')) {
      return Icons.account_balance_rounded;
    }
    if (key.contains('ssl')) return Icons.verified_user_outlined;
    return Icons.payments_outlined;
  }
}
