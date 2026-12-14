import 'dart:async';

import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/booked_ticket.dart';
import '../../../core/services/app_settings_service.dart';
import '../../../core/services/booking_storage_service.dart';
import '../../../core/services/firebase_auth_service.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/coupon_eligibility_helper.dart';
import '../../../core/utils/travel_date_helper.dart';
import '../../home/models/bus_model.dart';
import '../../select_seats/controllers/select_seats_controller.dart';
import '../models/payment_method.dart';

class PaymentController extends GetxController {
  late final BusModel bus;
  late final List<int> selectedSeats;
  late final String travelDate;
  late final List<Map<String, String>> passengers;
  final TextEditingController couponController = TextEditingController();

  List<PaymentMethodModel> paymentMethods = [];
  PaymentMethodModel? selectedMethod;
  bool isLoadingMethods = true;
  String? appliedCoupon;
  String appliedDiscountType = 'percent';
  int appliedDiscountValue = 0;
  bool isPaying = false;
  bool _isCompleted = false;
  List<int> conflictSeats = [];

  StreamSubscription<List<PaymentMethodModel>>? _methodsSub;
  StreamSubscription<Set<int>>? _seatsSub;

  bool get hasSeatConflict => conflictSeats.isNotEmpty;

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
    final rawDate = arguments['travelDate'] as String?;
    travelDate = (rawDate != null && rawDate.trim().isNotEmpty)
        ? rawDate.trim()
        : FirestoreService.formatTravelDate(
            bus.nextTripDate() ?? DateTime.now(),
          );
    passengers = List<Map<String, String>>.unmodifiable(
      arguments['passengers'] as List<Map<String, String>>,
    );

    _listenToPaymentMethods();
    _listenToSeatConflicts();
  }

  String get formattedTravelDate => TravelDateHelper.formatDisplayFromRaw(
    travelDate,
    fallback: bus.nextTripDate() ?? DateTime.now(),
  );

  void _listenToPaymentMethods() {
    if (!Get.isRegistered<FirestoreService>()) {
      paymentMethods = List.of(PaymentMethodModel.defaults);
      selectedMethod = paymentMethods.first;
      isLoadingMethods = false;
      return;
    }
    _methodsSub = Get.find<FirestoreService>().watchPaymentMethods().listen(
      (remote) {
        isLoadingMethods = false;
        paymentMethods = remote;
        if (paymentMethods.isEmpty) {
          selectedMethod = null;
        } else if (selectedMethod == null ||
            !paymentMethods.any((m) => m.id == selectedMethod!.id)) {
          selectedMethod = paymentMethods.first;
        }
        update();
      },
      onError: (_) {
        isLoadingMethods = false;
        update();
      },
    );
  }

  void _listenToSeatConflicts() {
    if (!Get.isRegistered<FirestoreService>()) return;
    _seatsSub = Get.find<FirestoreService>()
        .watchBookedSeats(bus.id, travelDate)
        .listen((booked) {
      if (isPaying || _isCompleted) return;
      final nextConflicts = selectedSeats.where(booked.contains).toList();
      final hadNew = nextConflicts.any((s) => !conflictSeats.contains(s));
      conflictSeats = nextConflicts;
      if (hadNew && Get.currentRoute == '/payment') {
        AppSnackbar.error(
          'seat_already_booked'.tr,
          'Seat(s) ${conflictSeats.join(', ')} already booked. Please pick another seat.',
        );
      }
      update();
    }, onError: (_) {});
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

    CouponRule? matched;
    String? errorKey;
    Map<String, String> errorParams = const {};
    try {
      final result = await Get.find<FirestoreService>().fetchActiveCoupon(
        code,
        subtotal: subtotal,
        busRoute: bus.route,
        busCategory: bus.category,
      );
      matched = result.coupon;
      errorKey = result.errorKey;
      errorParams = result.errorParams;
    } on Exception {
      matched = null;
    }

    if (matched == null) {
      update();
      final message = errorKey != null
          ? errorKey.trParams(errorParams)
          : 'enter_valid_coupon'.tr;
      AppSnackbar.error('invalid_coupon'.tr, message);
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

  void selectPaymentMethod(PaymentMethodModel method) {
    selectedMethod = method;
    update();
  }

  Future<void> payNow() async {
    final method = selectedMethod;
    if (isPaying || _isCompleted || method == null) return;
    if (hasSeatConflict) {
      AppSnackbar.error(
        'seat_already_booked'.tr,
        'Seat(s) ${conflictSeats.join(', ')} already booked. Please pick another seat.',
      );
      return;
    }

    isPaying = true;
    update();

    final seatsCtrl = Get.isRegistered<SelectSeatsController>()
        ? Get.find<SelectSeatsController>()
        : null;
    seatsCtrl?.setOwnBookingInProgress(true);

    final booking = BookedTicket(
      bookingId: 'RB${DateTime.now().microsecondsSinceEpoch}',
      busName: bus.name,
      route: bus.route,
      travelDate: travelDate,
      departureTime: bus.departs,
      arrivalTime: bus.arrives,
      seats: selectedSeats,
      totalAmount: totalAmount,
      currency: bus.currency,
      paymentMethod: method.name,
      createdAt: DateTime.now(),
    );
    try {
      final profile = await Get.find<AppSettingsService>().getUserProfile();
      final authUser = Get.find<FirebaseAuthService>().currentUser;
      final passengerEmail = await Get.find<FirestoreService>()
          .fetchCurrentUserEmail();
      final passengerName = passengers.isNotEmpty
          ? (passengers.first['name'] ?? profile.name)
          : profile.name;

      await Get.find<FirestoreService>().createBooking(
        ticket: booking,
        busId: bus.id,
        travelDate: travelDate,
        passengerName: passengerName,
        passengerPhone: authUser?.phoneNumber ?? profile.phone,
        passengerEmail: passengerEmail,
        discountAmount: discountAmount,
        couponCode: appliedCoupon,
      );
      await Get.find<BookingStorageService>().saveTicket(booking);
    } on SeatAlreadyBookedException catch (error) {
      seatsCtrl?.setOwnBookingInProgress(false);
      isPaying = false;
      update();
      AppSnackbar.error('seat_already_booked'.tr, error.message);
      return;
    } on Exception catch (error) {
      seatsCtrl?.setOwnBookingInProgress(false);
      isPaying = false;
      update();
      AppSnackbar.error('ticket_not_saved'.tr, error.toString());
      return;
    }

    _isCompleted = true;
    isPaying = false;
    await _seatsSub?.cancel();
    seatsCtrl?.clearSelectedSeats();
    update();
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
    _methodsSub?.cancel();
    _seatsSub?.cancel();
    couponController.dispose();
    super.onClose();
  }
}
