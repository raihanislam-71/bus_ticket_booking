import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../home/models/bus_model.dart';
import '../../search_buses/controllers/search_buses_controller.dart';
import '../models/seat_model.dart';

/// Controller managing row-stepped seat count, 3/4 column mode, and last row.
class SelectSeatsController extends GetxController {
  late BusModel bus;
  late String travelDate;
  late List<SeatModel> seats;
  int seatsPerRow = 4;
  int rowCount = 8;
  bool hasExtraLastSeat = false;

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
    rowCount = (bus.totalSeats ~/ seatsPerRow).clamp(_minRows, _maxRows);
    hasExtraLastSeat = bus.totalSeats % seatsPerRow == 1;
    _generateSeats();
    _loadBookedSeats();
  }

  String _resolveTravelDate(dynamic args) {
    if (args is Map && args['travelDate'] is String) {
      return args['travelDate'] as String;
    }
    if (Get.isRegistered<SearchBusesController>()) {
      final dt = Get.find<SearchBusesController>().travelDate;
      if (dt != null) return FirestoreService.formatTravelDate(dt);
    }
    return FirestoreService.formatTravelDate(DateTime.now());
  }

  Future<void> _loadBookedSeats() async {
    try {
      final booked = await Get.find<FirestoreService>().fetchBookedSeats(
        bus.id,
        travelDate,
      );
      if (booked.isEmpty) return;
      seats = seats
          .map(
            (s) => booked.contains(s.number)
                ? s.copyWith(status: SeatStatus.booked)
                : s,
          )
          .toList();
      update();
    } on Exception {
      // Keep local seat state if offline.
    }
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
    if (s.status == SeatStatus.booked) {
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
}
