import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/booked_ticket.dart';
import '../../../core/services/app_settings_service.dart';
import '../../../core/services/booking_storage_service.dart';
import '../../../core/services/firebase_auth_service.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../home/models/bus_model.dart';
import '../models/payment_method.dart';

class PaymentController extends GetxController {
  static const String demoCouponCode = 'RAI10';
  static const int couponDiscountPercent = 10;

  late final BusModel bus;
  late final List<int> selectedSeats;
  late final String travelDate;
  late final List<Map<String, String>> passengers;
  final TextEditingController couponController = TextEditingController();
  PaymentMethod selectedMethod = PaymentMethod.bkash;
  String? appliedCoupon;
  String appliedDiscountType = 'percent';
  int appliedDiscountValue = 0;

  @override
  void onInit() {
    super.onInit();
    final arguments = Get.arguments;
    if (arguments is! Map ||
        arguments['bus'] is! BusModel ||
        arguments['selectedSeats'] is! List<int> ||
        arguments['passengers'] is! List<Map<String, String>>) {
      throw ArgumentError.value(
        arguments,
        'arguments',
        'Payment requires bus, selected seats, and passenger details.',
      );
    }

    bus = arguments['bus'] as BusModel;
    selectedSeats = List<int>.unmodifiable(
      arguments['selectedSeats'] as List<int>,
    );
    travelDate = (arguments['travelDate'] as String?) ??
        FirestoreService.formatTravelDate(DateTime.now());
    passengers = List<Map<String, String>>.unmodifiable(
      arguments['passengers'] as List<Map<String, String>>,
    );
  }

  int get subtotal => bus.price * selectedSeats.length;

  int get discountAmount {
    if (appliedCoupon == null || appliedDiscountValue <= 0) return 0;
    if (appliedDiscountType == 'fixed') {
      return appliedDiscountValue.clamp(0, subtotal);
    }
    return subtotal * appliedDiscountValue ~/ 100;
  }

  int get totalAmount => subtotal - discountAmount;

  String formatAmount(int amount) => '${bus.currency} ${_groupDigits(amount)}';

  Future<void> applyCoupon() async {
    final code = couponController.text.trim().toUpperCase();
    appliedCoupon = null;
    appliedDiscountValue = 0;

    ({String code, String discountType, int discountValue})? matched;
    try {
      matched = await Get.find<FirestoreService>().fetchActiveCoupon(code);
    } on Exception {
      matched = null;
    }

    if (matched == null && code == demoCouponCode) {
      matched = (
        code: demoCouponCode,
        discountType: 'percent',
        discountValue: couponDiscountPercent,
      );
    }

    if (matched == null) {
      update();
      AppSnackbar.error('invalid_coupon'.tr, 'enter_valid_coupon'.tr);
      return;
    }

    appliedCoupon = matched.code;
    appliedDiscountType = matched.discountType;
    appliedDiscountValue = matched.discountValue;
    update();
    AppSnackbar.success(
      'coupon_applied'.tr,
      '${'you_saved'.tr} ${formatAmount(discountAmount)}.',
    );
  }

  void selectPaymentMethod(PaymentMethod method) {
    selectedMethod = method;
    update();
  }

  Future<void> payNow() async {
    final booking = BookedTicket(
      bookingId: 'RB${DateTime.now().microsecondsSinceEpoch}',
      busName: bus.name,
      route: bus.route,
      departureTime: bus.departs,
      arrivalTime: bus.arrives,
      seats: selectedSeats,
      totalAmount: totalAmount,
      currency: bus.currency,
      paymentMethod: selectedMethod.name,
      createdAt: DateTime.now(),
    );
    try {
      final profile = await Get.find<AppSettingsService>().getUserProfile();
      final authUser = Get.find<FirebaseAuthService>().currentUser;
      final passengerName = passengers.isNotEmpty
          ? (passengers.first['name'] ?? profile.name)
          : profile.name;

      await Get.find<FirestoreService>().createBooking(
        ticket: booking,
        busId: bus.id,
        travelDate: travelDate,
        passengerName: passengerName,
        passengerPhone: authUser?.phoneNumber ?? profile.phone,
        passengerEmail: authUser?.email ?? '',
        discountAmount: discountAmount,
        couponCode: appliedCoupon,
      );
      await Get.find<BookingStorageService>().saveTicket(booking);
    } on Exception catch (error) {
      AppSnackbar.error('ticket_not_saved'.tr, error.toString());
      return;
    }

    Get.toNamed('/e-ticket', arguments: booking);
  }

  String _groupDigits(int value) {
    final digits = value.toString();
    if (digits.length <= 3) return digits;
    final firstGroupLength = digits.length % 3 == 0 ? 3 : digits.length % 3;
    final groups = <String>[digits.substring(0, firstGroupLength)];
    for (var index = firstGroupLength; index < digits.length; index += 3) {
      groups.add(digits.substring(index, index + 3));
    }
    return groups.join(',');
  }

  @override
  void onClose() {
    couponController.dispose();
    super.onClose();
  }
}
