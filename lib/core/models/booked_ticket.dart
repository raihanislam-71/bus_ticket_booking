import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/travel_date_helper.dart';

class BookedTicket {
  const BookedTicket({
    required this.bookingId,
    required this.busName,
    required this.route,
    required this.travelDate,
    required this.departureTime,
    required this.arrivalTime,
    required this.seats,
    required this.totalAmount,
    required this.currency,
    required this.paymentMethod,
    required this.createdAt,
  });

  final String bookingId;
  final String busName;
  final String route;
  final String travelDate;
  final String departureTime;
  final String arrivalTime;
  final List<int> seats;
  final int totalAmount;
  final String currency;
  final String paymentMethod;
  final DateTime createdAt;

  String get formattedTravelDate =>
      TravelDateHelper.formatDisplayFromRaw(travelDate, fallback: createdAt);

  String get formattedPdfTravelDate => TravelDateHelper.formatDisplayFromRaw(
    travelDate,
    fallback: createdAt,
    bangla: false,
  );

  bool get isExpired => TravelDateHelper.isTicketExpired(
    travelDate: travelDate,
    departureTime: departureTime,
    arrivalTime: arrivalTime,
    fallbackDate: createdAt,
  );

  Map<String, Object> toJson() => {
    'bookingId': bookingId,
    'busName': busName,
    'route': route,
    'travelDate': travelDate,
    'departureTime': departureTime,
    'arrivalTime': arrivalTime,
    'seats': seats,
    'totalAmount': totalAmount,
    'currency': currency,
    'paymentMethod': paymentMethod,
    'createdAt': createdAt.toIso8601String(),
  };

  factory BookedTicket.fromJson(Map<String, dynamic> json) {
    final seats = json['seats'];
    if (seats is! List || seats.any((seat) => seat is! int)) {
      throw const FormatException('Ticket seats are invalid.');
    }
    final createdAt = _parseDate(json['createdAt']);
    final rawTravelDate = json['travelDate'];
    final travelDate = rawTravelDate is String && rawTravelDate.trim().isNotEmpty
        ? rawTravelDate.trim()
        : TravelDateHelper.formatStorageDate(createdAt);

    return BookedTicket(
      bookingId: _requiredString(json, 'bookingId'),
      busName: _requiredString(json, 'busName'),
      route: _requiredString(json, 'route'),
      travelDate: travelDate,
      departureTime: _requiredString(json, 'departureTime'),
      arrivalTime: _requiredString(json, 'arrivalTime'),
      seats: List<int>.unmodifiable(seats.cast<int>()),
      totalAmount: _requiredInt(json, 'totalAmount'),
      currency: _requiredString(json, 'currency'),
      paymentMethod: _requiredString(json, 'paymentMethod'),
      createdAt: createdAt,
    );
  }

  static DateTime _parseDate(dynamic raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is String && raw.isNotEmpty) return DateTime.parse(raw);
    throw const FormatException('Ticket field "createdAt" is invalid.');
  }

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.isEmpty) {
      throw FormatException('Ticket field "$key" is invalid.');
    }
    return value;
  }

  static int _requiredInt(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! int) {
      throw FormatException('Ticket field "$key" is invalid.');
    }
    return value;
  }
}
