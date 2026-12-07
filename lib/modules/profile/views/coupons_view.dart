import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/utils/app_snackbar.dart';

typedef ActiveCoupon = ({
  String code,
  String discountType,
  int discountValue,
  DateTime? expiresAt,
});

/// Screen displaying active coupons from Firestore with one-tap copy.
class CouponsView extends StatefulWidget {
  const CouponsView({super.key});

  @override
  State<CouponsView> createState() => _CouponsViewState();
}

class _CouponsViewState extends State<CouponsView> {
  late Future<List<ActiveCoupon>> _couponsFuture;

  @override
  void initState() {
    super.initState();
    _couponsFuture = _loadCoupons();
    if (Get.isRegistered<NotificationService>()) {
      Get.find<NotificationService>().markCouponsAsSeen();
    }
  }

  Future<List<ActiveCoupon>> _loadCoupons() {
    if (!Get.isRegistered<FirestoreService>()) {
      return Future.value(const []);
    }
    return Get.find<FirestoreService>().fetchActiveCoupons();
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = AppTheme.scaffoldBg(context);
    final titleColor = AppTheme.titleColor(context);
    final mutedColor = AppTheme.mutedColor(context);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        surfaceTintColor: bgColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: Get.back<void>,
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: titleColor,
            size: 20,
          ),
        ),
        title: Text(
          'my_coupons'.tr,
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: titleColor,
          ),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: FutureBuilder<List<ActiveCoupon>>(
            future: _couponsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final coupons = snapshot.data ?? const [];
              if (coupons.isEmpty) {
                return Center(
                  child: Text(
                    'no_coupons_available'.tr,
                    style: TextStyle(fontSize: 15, color: mutedColor),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                itemCount: coupons.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) =>
                    _CouponCard(coupon: coupons[index]),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CouponCard extends StatelessWidget {
  const _CouponCard({required this.coupon});

  final ActiveCoupon coupon;

  @override
  Widget build(BuildContext context) {
    final isDark = AppTheme.isDark(context);
    final titleColor = AppTheme.titleColor(context);
    final mutedColor = AppTheme.mutedColor(context);
    final discountLabel = coupon.discountType == 'fixed'
        ? '৳${coupon.discountValue} OFF'
        : '${coupon.discountValue}% OFF';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBg(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.borderColor(context)),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.orange.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.local_offer_rounded,
              color: AppColors.orange,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  coupon.code,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: titleColor,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  discountLabel,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.orange,
                  ),
                ),
                if (coupon.expiresAt != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    '${'expires_on'.tr}: ${_fmtDate(coupon.expiresAt!)}',
                    style: TextStyle(fontSize: 12, color: mutedColor),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: coupon.code));
              AppSnackbar.success('my_coupons'.tr, 'coupon_copied'.tr);
            },
            icon: Icon(
              Icons.copy_rounded,
              color: isDark ? AppColors.paleBlue : AppColors.navy,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  String _fmtDate(DateTime dt) => '${dt.day}/${dt.month}/${dt.year}';
}
