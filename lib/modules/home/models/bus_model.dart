/// Model representing a bus item displayed across home and search screens.
class BusModel {
  const BusModel({
    required this.id,
    required this.name,
    required this.route,
    required this.departs,
    required this.arrives,
    required this.duration,
    required this.distance,
    required this.imagePath,
    required this.rating,
    required this.reviewsLabel,
    required this.price,
    required this.currency,
    required this.category,
    this.boardingPoint = '',
    this.dropOffPoint = '',
    this.stops = const [],
    this.oldPrice,
    this.totalSeats = 32,
    this.seatsPerRow = 4,
    this.lastRowSeats,
    this.customFeatures = const [],
  });

  final String id;
  final String name;
  final String route;
  final String departs;
  final String arrives;
  final String duration;
  final String distance;
  final String imagePath;
  final double rating;
  final String reviewsLabel;
  final int price;
  final int? oldPrice;
  final String currency;
  final String category;
  final String boardingPoint;
  final String dropOffPoint;
  final List<String> stops;
  final int totalSeats;
  final int seatsPerRow;
  final int? lastRowSeats;
  final List<String> customFeatures;

  String get formattedPrice => '$currency $price';
  String? get formattedOldPrice =>
      oldPrice != null ? '$currency $oldPrice' : null;

  List<String> get features {
    if (customFeatures.isNotEmpty) return customFeatures;
    final value = category.toLowerCase();
    return [
      if (value.contains('non ac'))
        'Non AC'
      else if (value.contains('ac'))
        'AC',
      'WiFi',
      'Comfortable',
      if (value.contains('sleeper')) 'Sleeper',
    ];
  }

  /// Creates a [BusModel] from a Firestore `buses` document.
  factory BusModel.fromFirestore(String id, Map<String, dynamic> data) {
    final stopsRaw = data['stops'];
    final featuresRaw = data['features'];
    final reviewsCount = (data['reviewsCount'] as num?)?.toInt() ?? 0;
    final label = (data['reviewsLabel'] as String?) ??
        (reviewsCount > 0 ? '($reviewsCount ratings)' : '(0 ratings)');

    return BusModel(
      id: id,
      name: (data['name'] as String?) ?? '',
      route: (data['route'] as String?) ?? '',
      departs: (data['departs'] as String?) ?? '',
      arrives: (data['arrives'] as String?) ?? '',
      duration: (data['duration'] as String?) ?? '',
      distance: (data['distance'] as String?) ?? '',
      imagePath: (data['imageUrl'] as String?) ??
          (data['imagePath'] as String?) ??
          '',
      rating: (data['rating'] as num?)?.toDouble() ?? 4.5,
      reviewsLabel: label,
      price: (data['price'] as num?)?.toInt() ?? 0,
      oldPrice: (data['oldPrice'] as num?)?.toInt(),
      currency: (data['currency'] as String?) ?? '৳',
      category: (data['category'] as String?) ?? 'AC',
      boardingPoint: (data['boardingPoint'] as String?) ?? '',
      dropOffPoint: (data['dropOffPoint'] as String?) ?? '',
      stops: stopsRaw is List ? stopsRaw.map((e) => '$e').toList() : const [],
      totalSeats: (data['totalSeats'] as num?)?.toInt() ?? 32,
      seatsPerRow: ((data['seatsPerRow'] ??
                  data['columns'] ??
                  data['colCount']) as num?)
              ?.toInt() ??
          4,
      lastRowSeats:
          ((data['lastRowSeats'] ?? data['rearSeats']) as num?)?.toInt(),
      customFeatures: featuresRaw is List
          ? featuresRaw.map((e) => '$e').where((e) => e.isNotEmpty).toList()
          : const [],
    );
  }

  BusModel copyWith({
    double? rating,
    String? reviewsLabel,
  }) {
    return BusModel(
      id: id,
      name: name,
      route: route,
      departs: departs,
      arrives: arrives,
      duration: duration,
      distance: distance,
      imagePath: imagePath,
      rating: rating ?? this.rating,
      reviewsLabel: reviewsLabel ?? this.reviewsLabel,
      price: price,
      oldPrice: oldPrice,
      currency: currency,
      category: category,
      boardingPoint: boardingPoint,
      dropOffPoint: dropOffPoint,
      stops: stops,
      totalSeats: totalSeats,
      seatsPerRow: seatsPerRow,
      lastRowSeats: lastRowSeats,
      customFeatures: customFeatures,
    );
  }
}
