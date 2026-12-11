import 'dart:async';

import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/travel_date_helper.dart';
import '../../home/models/bus_model.dart';
import '../models/seat_model.dart';

/// Controller managing seat layout from bus config and live Firestore seat state.
class SelectSeatsController extends GetxController {
  late BusModel bus;
  late String travelDate;
  late List<SeatModel> seats;
  int seatsPerRow = 4;
  int rowCount = 8;
  bool hasExtraLastSeat = false;
  bool _suppressOwnConflictAlert = false;
  StreamSubscription<Set<int>>? _seatsSub;
  StreamSubscription<Set<int>>? _mySeatsSub;
  Set<int> _bookedSeats = <int>{};
  Set<int> _myBookedSeats = <int>{};

  static const int _minRows = 2;
  static const int _maxRows = 15;

  static const BusModel _defaultBus = BusModel(
    id: 'bus_1',
    name: 'Rai Bus Premium',
    route: 'Dhaka → Chittagong',
    departs: '08:00 AM',
    arrives: '02:30 PM',
    duration: '6h 30m',
    distance: '410 km',
    imagePath: AppAssets.splashBgImage,
    rating: 4.8,
    reviewsLabel: '(326 ratings)',
    price: 750,
    oldPrice: 900,
    currency: '৳',
    category: 'AC',
    boardingPoint: 'Dhaka – Gabtoli Bus Terminal',
    dropOffPoint: 'Chattogram – Dampara Bus Terminal',
    stops: ['Cumilla', 'Feni'],
  );

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    bus = args is BusModel
        ? args
        : (args is Map && args['bus'] is BusModel
            ? args['bus'] as BusModel
            : _defaultBus);
    travelDate = _resolveTravelDate(args);
    seatsPerRow = bus.seatsPerRow.clamp(3, 4);
    hasExtraLastSeat = bus.lastRowSeats != null
        ? bus.lastRowSeats! > seatsPerRow
        : bus.totalSeats % seatsPerRow == 1;
    rowCount = (bus.totalSeats ~/ seatsPerRow).clamp(_minRows, _maxRows);
    _generateSeats();
    _listenToBookedSeats();
  }

  String _resolveTravelDate(dynamic args) {
    if (args is Map && args['travelDate'] is String) {
      final raw = (args['travelDate'] as String).trim();
      if (raw.isNotEmpty) return raw;
    }
    return FirestoreService.formatTravelDate(
      bus.nextTripDate() ?? DateTime.now(),
    );
  }

  String get formattedTravelDate => TravelDateHelper.formatDisplayFromRaw(
    travelDate,
    fallback: DateTime.now(),
  );

  void _listenToBookedSeats() {
    if (!Get.isRegistered<FirestoreService>()) return;
    final firestore = Get.find<FirestoreService>();
    _seatsSub = firestore
        .watchBookedSeats(bus.id, travelDate)
        .listen((booked) {
      _bookedSeats = booked;
      _syncSeatStatuses(checkConflicts: true);
    }, onError: (_) {});

    _mySeatsSub = firestore
        .watchUserBookedSeats(bus.id, travelDate)
        .listen((mine) {
      _myBookedSeats = mine;
      _syncSeatStatuses(checkConflicts: false);
    }, onError: (_) {});
  }

  void _syncSeatStatuses({required bool checkConflicts}) {
    final conflicts = <int>[];
    seats = seats.map((s) {
      if (_bookedSeats.contains(s.number) || _myBookedSeats.contains(s.number)) {
        if (checkConflicts && s.status == SeatStatus.selected) {
          conflicts.add(s.number);
        }
        final status = _myBookedSeats.contains(s.number)
            ? SeatStatus.bookedByMe
            : SeatStatus.booked;
        return s.copyWith(status: status);
      }
      if (s.status == SeatStatus.booked || s.status == SeatStatus.bookedByMe) {
        return s.copyWith(status: SeatStatus.available);
      }
      return s;
    }).toList();

    if (conflicts.isNotEmpty &&
        !_suppressOwnConflictAlert &&
        Get.currentRoute != '/e-ticket') {
      AppSnackbar.error(
        'seat_already_booked'.tr,
        '${'seat_label'.tr} ${conflicts.join(', ')} ${'already_booked'.tr}',
      );
    }
    update();
  }

  void setOwnBookingInProgress(bool active) {
    _suppressOwnConflictAlert = active;
  }

  void clearSelectedSeats() {
    _suppressOwnConflictAlert = true;
    final selectedNums = selectedSeatNumbers.toSet();
    _myBookedSeats = {..._myBookedSeats, ...selectedNums};
    _bookedSeats = {..._bookedSeats, ...selectedNums};
    seats = seats
        .map(
          (s) => s.status == SeatStatus.selected
              ? s.copyWith(status: SeatStatus.bookedByMe)
              : s,
        )
        .toList();
    update();
  }

  int get totalSeats => (rowCount * seatsPerRow) + (hasExtraLastSeat ? 1 : 0);
  int get totalRowCount => rowCount;
  int get lastRowSeatCount => hasExtraLastSeat ? seatsPerRow + 1 : 0;

  void _generateSeats() {
    seats = List.generate(totalSeats, (i) {
      return SeatModel(number: i + 1, status: SeatStatus.available);
    });
  }

  List<int> get selectedSeatNumbers => seats
      .where((s) => s.status == SeatStatus.selected)
      .map((s) => s.number)
      .toList();

  String get selectedSeatsLabel => selectedSeatNumbers.isEmpty
      ? 'none_selected'.tr
      : selectedSeatNumbers.join(', ');

  int get totalPrice => selectedSeatNumbers.length * bus.price;

  String get formattedTotalPrice => '${bus.currency}${_fmt(totalPrice)}';
  String get formattedUnitPrice => '${bus.currency}${_fmt(bus.price)}';

  void toggleSeat(int seatNumber) {
    final i = seats.indexWhere((s) => s.number == seatNumber);
    if (i == -1) return;
    final s = seats[i];
    if (s.status == SeatStatus.booked || s.status == SeatStatus.bookedByMe) {
      AppSnackbar.error('${'seat_label'.tr} $seatNumber', 'already_booked'.tr);
      return;
    }
    final next = s.status == SeatStatus.selected
        ? SeatStatus.available
        : SeatStatus.selected;
    seats[i] = s.copyWith(status: next);
    update();
  }

  void proceedToPassengerDetails() {
    final parsed = TravelDateHelper.parseStorageDate(travelDate);
    if (parsed == null || !TravelDateHelper.isWithinBookingWindow(parsed)) {
      AppSnackbar.error('error'.tr, 'booking_window_error'.tr);
      return;
    }
    if (selectedSeatNumbers.isEmpty) {
      AppSnackbar.error('no_seat_title'.tr, 'select_one_seat'.tr);
      return;
    }
    Get.toNamed(
      '/passenger-details',
      arguments: {
        'bus': bus,
        'selectedSeats': selectedSeatNumbers,
        'travelDate': travelDate,
      },
    );
  }

  String _fmt(int v) {
    final s = v.toString();
    if (s.length <= 3) return s;
    return '${s.substring(0, s.length - 3)},${s.substring(s.length - 3)}';
  }

  @override
  void onClose() {
    _seatsSub?.cancel();
    _mySeatsSub?.cancel();
    super.onClose();
  }
}
