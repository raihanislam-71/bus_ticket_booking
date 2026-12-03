import 'package:cloud_firestore/cloud_firestore.dart';

class BusReview {
  const BusReview({
    required this.name,
    required this.rating,
    required this.date,
    required this.comment,
  });

  final String name;
  final int rating;
  final DateTime date;
  final String comment;

  factory BusReview.fromFirestore(Map<String, dynamic> data) {
    final rawDate = data['createdAt'];
    final DateTime parsedDate;
    if (rawDate is Timestamp) {
      parsedDate = rawDate.toDate();
    } else if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    } else {
      parsedDate = DateTime.now();
    }

    return BusReview(
      name: (data['userName'] as String?) ?? (data['name'] as String?) ?? 'User',
      rating: (data['rating'] as num?)?.toInt() ?? 5,
      date: parsedDate,
      comment: (data['comment'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toFirestore({String? userId}) => {
    'userId': ?userId,
    'userName': name,
    'rating': rating,
    'comment': comment,
    'createdAt': FieldValue.serverTimestamp(),
  };
}
