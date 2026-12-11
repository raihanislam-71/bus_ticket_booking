import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_theme.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/services/notification_service.dart';
import '../widgets/coupon_ticket_card.dart';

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
                separatorBuilder: (_, _) => const SizedBox(height: 16),
                itemBuilder: (context, index) =>
                    CouponTicketCard(coupon: coupons[index]),
              );
            },
          ),
        ),
      ),
    );
  }
}
