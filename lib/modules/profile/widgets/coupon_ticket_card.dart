import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_theme.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/coupon_eligibility_helper.dart';

typedef ActiveCoupon = CouponRule;

/// Ticket-style coupon card matching the purple gradient & dashed code box UI.
class CouponTicketCard extends StatelessWidget {
  const CouponTicketCard({super.key, required this.coupon});

  final ActiveCoupon coupon;

  static const Color _purpleDark = Color(0xFF5E17EB);
  static const Color _purpleLight = Color(0xFF8B5CF6);
  static const Color _badgeYellow = Color(0xFFFACC15);

  @override
  Widget build(BuildContext context) {
    final bgColor = AppTheme.scaffoldBg(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildTopBanner(),
          _buildNotchedDivider(bgColor),
          _buildBottomSection(),
        ],
      ),
    );
  }

  Widget _buildTopBanner() {
    final amountText = coupon.discountType == 'fixed'
        ? '৳${coupon.discountValue}'
        : '${coupon.discountValue}%';
    final subtitle = coupon.description.isNotEmpty
        ? coupon.description
        : (coupon.discountType == 'fixed'
              ? 'Flat Discount on your booking'
              : 'Percentage Discount on your booking');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_purpleDark, _purpleLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  coupon.name.isNotEmpty
                      ? coupon.name.toUpperCase()
                      : 'COUPON',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white.withValues(alpha: 0.9),
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _badgeYellow,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  coupon.isNewUserOnly ? 'NEW USER ONLY' : 'ACTIVE OFFER',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1F2937),
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                amountText,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'OFF',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.92),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotchedDivider(Color notchColor) {
    return Container(
      color: Colors.white,
      height: 20,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(double.infinity, 1),
            painter: _DashedLinePainter(color: const Color(0xFFD1D5DB)),
          ),
          Positioned(left: -10, child: _notchCircle(notchColor)),
          Positioned(right: -10, child: _notchCircle(notchColor)),
        ],
      ),
    );
  }

  Widget _notchCircle(Color color) => Container(
    width: 20,
    height: 20,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );

  Widget _buildBottomSection() {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
      child: Column(
        children: [
          CustomPaint(
            painter: _DashedBorderPainter(
              color: const Color(0xFFD8D0F8),
              radius: 12,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F7FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      coupon.code,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: _purpleDark,
                        letterSpacing: 2.2,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: coupon.code));
                      AppSnackbar.success('my_coupons'.tr, 'coupon_copied'.tr);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _purpleDark,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Copy',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            children: [
              _metaRich(
                'Min spend ',
                coupon.minSpend > 0 ? '৳${coupon.minSpend}' : 'None',
              ),
              _metaRich('Valid ', coupon.validRoutes),
              if (coupon.coachClass.toLowerCase() != 'all coaches')
                _metaRich('Coach ', coupon.coachClass),
              if (coupon.expiresAt != null)
                Text(
                  '⏳ Ends ${_fmtDate(coupon.expiresAt!)}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFDC2626),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metaRich(String label, String value) => Text.rich(
    TextSpan(
      text: label,
      style: const TextStyle(fontSize: 11.5, color: Color(0xFF6B7280)),
      children: [
        TextSpan(
          text: value,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: Color(0xFF1F2937),
          ),
        ),
      ],
    ),
  );

  String _fmtDate(DateTime dt) => '${dt.month}/${dt.day}/${dt.year}';
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    const dashWidth = 5.0;
    const dashSpace = 4.0;
    double x = 14;
    while (x < size.width - 14) {
      canvas.drawLine(Offset(x, 0), Offset(x + dashWidth, 0), paint);
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) => false;
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.radius});
  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      double dist = 0;
      while (dist < metric.length) {
        final next = dist + 5;
        canvas.drawPath(metric.extractPath(dist, next), paint);
        dist = next + 4;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) => false;
}
