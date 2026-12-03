import 'package:get/get.dart';

import '../../../core/services/firestore_service.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../home/models/bus_model.dart';
import '../models/bus_review.dart';

enum ReviewSort { mostRecent, highestRating, lowestRating }

class BusReviewsController extends GetxController {
  late final BusModel bus;
  ReviewSort selectedSort = ReviewSort.mostRecent;

  final List<BusReview> _reviews = [
    BusReview(
      name: 'Aisha Rahman',
      rating: 5,
      date: DateTime(2026, 3, 12),
      comment:
          'The sleeper seats were clean and very comfortable. The AC worked well, and the overnight ride to Chattogram was smooth.',
    ),
    BusReview(
      name: 'Omar Khan',
      rating: 4,
      date: DateTime(2026, 3, 8),
      comment:
          'Comfortable seats and a helpful crew. Boarding was a little late, but the journey itself was pleasant.',
    ),
    BusReview(
      name: 'Priya Sengupta',
      rating: 5,
      date: DateTime(2026, 3, 2),
      comment:
          'Perfect for an overnight trip. The coach was tidy, the AC was comfortable and I arrived feeling well rested.',
    ),
    BusReview(
      name: 'Rafiq Hasan',
      rating: 5,
      date: DateTime(2026, 2, 24),
      comment:
          'A smooth journey with friendly staff. I would happily travel with this bus again.',
    ),
  ];

  @override
  void onInit() {
    super.onInit();
    final arguments = Get.arguments;
    if (arguments is! BusModel) {
      throw ArgumentError.value(
        arguments,
        'arguments',
        'Bus reviews requires a BusModel.',
      );
    }
    bus = arguments;
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    try {
      final remote = await Get.find<FirestoreService>().fetchBusReviews(bus.id);
      if (remote.isNotEmpty) {
        _reviews
          ..clear()
          ..addAll(remote);
        update();
      }
    } on Exception {
      // Keep fallback reviews if offline or empty.
    }
  }

  List<BusReview> get reviews {
    final sorted = List<BusReview>.of(_reviews);
    switch (selectedSort) {
      case ReviewSort.mostRecent:
        sorted.sort((a, b) => b.date.compareTo(a.date));
      case ReviewSort.highestRating:
        sorted.sort((a, b) => b.rating.compareTo(a.rating));
      case ReviewSort.lowestRating:
        sorted.sort((a, b) => a.rating.compareTo(b.rating));
    }
    return sorted;
  }

  double get averageRating {
    if (_reviews.isEmpty) return 0;
    final total = _reviews.fold<int>(0, (sum, item) => sum + item.rating);
    return total / _reviews.length;
  }

  Map<int, int> get ratingPercentages {
    final total = _reviews.length;
    if (total == 0) {
      return const {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    }
    return {
      for (var star = 5; star >= 1; star--)
        star: ((_reviews.where((r) => r.rating == star).length / total) * 100)
            .round(),
    };
  }

  String get reviewCountLabel => '${_reviews.length} ${'reviews'.tr}';

  void selectSort(ReviewSort sort) {
    if (selectedSort == sort) return;
    selectedSort = sort;
    update();
  }

  void writeReview() {
    Get.toNamed('/write-review');
  }

  Future<void> addReview({
    required String name,
    required int rating,
    required String comment,
  }) async {
    final review = BusReview(
      name: name.trim(),
      rating: rating,
      date: DateTime.now(),
      comment: comment.trim(),
    );
    _reviews.insert(0, review);
    update();
    Get.back<void>();
    try {
      await Get.find<FirestoreService>().addBusReview(
        busId: bus.id,
        review: review,
      );
    } on Exception {
      // Review remains visible locally even if offline.
    }
    AppSnackbar.success('success'.tr, 'review_submitted'.tr);
  }
}
