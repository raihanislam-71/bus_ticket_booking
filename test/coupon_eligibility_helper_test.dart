import 'package:flutter_test/flutter_test.dart';
import 'package:bus_ticket_booking/core/utils/coupon_eligibility_helper.dart';

void main() {
  group('CouponRule.isUnlockedForUser', () {
    test('requires minSeats in a single booking and respects globalLimit', () {
      final rule = CouponRule.fromMap('c1', {
        'code': 'LOYAL3',
        'discountType': 'percent',
        'discountValue': 15,
        'minSeats': 3,
        'totalLimit': 50,
        'claimedCount': 49,
        'claimedBy': <String>[],
      });

      expect(
        rule.isUnlockedForUser(
          uid: 'u1',
          maxSingleBookingSeats: 2,
          usage: const {},
          newUserCouponBlocked: false,
        ),
        isFalse,
      );
      expect(
        rule.isUnlockedForUser(
          uid: 'u1',
          maxSingleBookingSeats: 3,
          usage: const {},
          newUserCouponBlocked: false,
        ),
        isTrue,
      );

      final fullRule = CouponRule.fromMap('c1', {
        'code': 'LOYAL3',
        'discountType': 'percent',
        'discountValue': 15,
        'minSeats': 3,
        'totalLimit': 50,
        'claimedCount': 50,
        'claimedBy': ['u_existing'],
      });

      expect(
        fullRule.isUnlockedForUser(
          uid: 'u_new',
          maxSingleBookingSeats: 4,
          usage: const {},
          newUserCouponBlocked: false,
        ),
        isFalse,
      );
      expect(
        fullRule.isUnlockedForUser(
          uid: 'u_existing',
          maxSingleBookingSeats: 0,
          usage: const {},
          newUserCouponBlocked: false,
        ),
        isTrue,
      );
    });
  });

  group('CouponRule.validateCheckout', () {
    test('checks minSpend, route, and coach without re-checking minSeats', () {
      final rule = CouponRule.fromMap('c2', {
        'code': 'VIP20',
        'campaign': 'VIP Offer',
        'discountType': 'percent',
        'discountValue': 20,
        'minSeats': 3,
        'minSpend': 1000,
        'route': 'Dhaka - Chittagong',
        'coachClass': 'AC',
      });
      expect(rule.name, 'VIP Offer');

      expect(
        rule.validateCheckout(
          subtotal: 800,
          busRoute: 'Dhaka - Chittagong',
          busCategory: 'AC',
        )?.key,
        'coupon_min_spend_error',
      );
      expect(
        rule.validateCheckout(
          subtotal: 1200,
          busRoute: 'Dhaka - Sylhet',
          busCategory: 'AC',
        )?.key,
        'coupon_route_error',
      );
      expect(
        rule.validateCheckout(
          subtotal: 1200,
          busRoute: 'Dhaka - Chittagong',
          busCategory: 'Non AC',
        )?.key,
        'coupon_coach_error',
      );
      expect(
        rule.validateCheckout(
          subtotal: 1200,
          busRoute: 'Dhaka → Chittagong',
          busCategory: 'ac',
        ),
        isNull,
      );
    });
  });
}
