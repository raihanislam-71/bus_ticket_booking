import 'package:get/get.dart';

import '../../../core/services/firestore_service.dart';
import '../../home/models/bus_model.dart';

class BusDetailsController extends GetxController {
  late final BusModel bus;
  double? _averageRating;
  int? _reviewsCount;

  @override
  void onInit() {
    super.onInit();
    final arguments = Get.arguments;
    if (arguments is! BusModel) {
      throw ArgumentError.value(
        arguments,
        'arguments',
        'Bus details requires a BusModel.',
      );
    }
    bus = arguments;
    _loadReviewSummary();
  }

  double get displayRating => _averageRating ?? bus.rating;

  String get displayReviewsLabel {
    final count = _reviewsCount;
    if (count == null) return bus.reviewsLabel;
    return '($count ratings)';
  }

  Future<void> _loadReviewSummary() async {
    if (!Get.isRegistered<FirestoreService>()) return;
    try {
      final reviews =
          await Get.find<FirestoreService>().fetchBusReviews(bus.id);
      _reviewsCount = reviews.length;
      if (reviews.isNotEmpty) {
        final total = reviews.fold<int>(0, (sum, r) => sum + r.rating);
        _averageRating =
            double.parse((total / reviews.length).toStringAsFixed(1));
      } else {
        _averageRating = null;
      }
      update();
    } on Exception {
      // Keep bus model fallback if offline.
    }
  }

  String get origin => _routePlaces.first;
  String get destination => _routePlaces.last;

  List<String> get _routePlaces {
    final places = bus.route.split('→').map((place) => place.trim()).toList();
    if (places.length < 2 || places.any((place) => place.isEmpty)) {
      return [bus.route, 'Destination'];
    }
    return [places.first, places.last];
  }

  void selectSeats() {
    Get.toNamed('/select-seats', arguments: bus);
  }

  Future<void> showAllReviews() async {
    await Get.toNamed('/bus-reviews', arguments: bus);
    await _loadReviewSummary();
  }
}
