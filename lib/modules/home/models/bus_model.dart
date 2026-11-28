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

  String get formattedPrice => '$currency $price';
  String? get formattedOldPrice =>
      oldPrice != null ? '$currency $oldPrice' : null;

  List<String> get features {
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
}
