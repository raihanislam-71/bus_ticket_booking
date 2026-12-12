import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../modules/bus_reviews/models/bus_review.dart';
import '../../modules/home/models/bus_model.dart';
import '../../modules/payment/models/payment_method.dart';
import '../../modules/profile/models/counter_support_model.dart';
import '../constants/api_endpoints.dart';
import '../models/booked_ticket.dart';
import '../models/notification_model.dart';

/// Thrown when a selected seat was booked by admin or another user first.
class SeatAlreadyBookedException implements Exception {
  const SeatAlreadyBookedException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Centralized Cloud Firestore service for buses, seats, bookings, and notices.
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get currentUid => _auth.currentUser?.uid;

  Future<String> fetchCurrentUserEmail() async {
    final uid = currentUid;
    if (uid == null) return '';
    final email = (await _usersRef.doc(uid).get()).data()?['email'];
    return email is String ? email.trim() : '';
  }

  CollectionReference<Map<String, dynamic>> get _busesRef =>
      _db.collection(ApiEndpoints.firebaseCollectionBuses);
  CollectionReference<Map<String, dynamic>> get _bookingsRef =>
      _db.collection(ApiEndpoints.firebaseCollectionBookings);
  CollectionReference<Map<String, dynamic>> get _tripSeatsRef =>
      _db.collection(ApiEndpoints.firebaseCollectionTripSeats);
  CollectionReference<Map<String, dynamic>> get _noticesRef =>
      _db.collection(ApiEndpoints.firebaseCollectionNotifications);
  CollectionReference<Map<String, dynamic>> get _couponsRef =>
      _db.collection(ApiEndpoints.firebaseCollectionCoupons);
  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _db.collection(ApiEndpoints.firebaseCollectionUsers);
  CollectionReference<Map<String, dynamic>> get _paymentMethodsRef =>
      _db.collection(ApiEndpoints.firebaseCollectionPaymentMethods);
  CollectionReference<Map<String, dynamic>> get _counterSupportRef =>
      _db.collection(ApiEndpoints.firebaseCollectionCounterSupport);

  static String formatTravelDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<List<BusModel>> fetchActiveBuses() async {
    final snapshot = await _busesRef.where('isActive', isEqualTo: true).get();
    final buses = snapshot.docs
        .map((doc) => BusModel.fromFirestore(doc.id, doc.data()))
        .toList();
    return _enrichBusesWithReviews(buses);
  }

  /// Streams active buses published by admin in real time.
  Stream<List<BusModel>> watchActiveBuses() {
    return _busesRef
        .where('isActive', isEqualTo: true)
        .snapshots()
        .asyncMap(
          (snap) => _enrichBusesWithReviews(
            snap.docs
                .map((doc) => BusModel.fromFirestore(doc.id, doc.data()))
                .toList(),
          ),
        );
  }

  Future<List<BusModel>> _enrichBusesWithReviews(List<BusModel> buses) async {
    return Future.wait(
      buses.map((bus) async {
        try {
          final snap = await _busesRef
              .doc(bus.id)
              .collection(ApiEndpoints.firebaseCollectionReviews)
              .get();
          if (snap.docs.isEmpty) {
            return bus.copyWith(rating: 0.0, reviewsLabel: '(0 ratings)');
          }
          final total = snap.docs.fold<int>(
            0,
            (acc, d) => acc + ((d.data()['rating'] as num?)?.toInt() ?? 0),
          );
          final avg = double.parse(
            (total / snap.docs.length).toStringAsFixed(1),
          );
          return bus.copyWith(
            rating: avg,
            reviewsLabel: '(${snap.docs.length} ratings)',
          );
        } on Exception {
          return bus;
        }
      }),
    );
  }

  /// Fetches already-booked seat numbers from `trip_seats/{busId}_{travelDate}`.
  Future<Set<int>> fetchBookedSeats(String busId, String travelDate) async {
    final doc = await _tripSeatsRef.doc('${busId}_$travelDate').get();
    final data = doc.data();
    if (data == null || data['bookedSeats'] is! List) return <int>{};
    return (data['bookedSeats'] as List)
        .whereType<num>()
        .map((n) => n.toInt())
        .toSet();
  }

  /// Streams booked seat numbers in real time for [busId] and [travelDate].
  Stream<Set<int>> watchBookedSeats(String busId, String travelDate) {
    return _tripSeatsRef.doc('${busId}_$travelDate').snapshots().map((doc) {
      final raw = doc.data()?['bookedSeats'];
      if (raw is! List) return <int>{};
      return raw.whereType<num>().map((n) => n.toInt()).toSet();
    });
  }

  /// Streams seat numbers booked by the current user for [busId] and [travelDate].
  Stream<Set<int>> watchUserBookedSeats(String busId, String travelDate) {
    final uid = currentUid;
    if (uid == null) return Stream.value(const <int>{});
    return _bookingsRef
        .where('userId', isEqualTo: uid)
        .where('busId', isEqualTo: busId)
        .where('travelDate', isEqualTo: travelDate)
        .snapshots()
        .map((snap) {
          final seats = <int>{};
          for (final doc in snap.docs) {
            final data = doc.data();
            if (data['status'] == 'cancelled') continue;
            final raw = data['seats'];
            if (raw is List) {
              seats.addAll(raw.whereType<num>().map((n) => n.toInt()));
            }
          }
          return seats;
        });
  }

  /// Atomically reserves seats in `trip_seats` and creates a `bookings` doc.
  Future<void> createBooking({
    required BookedTicket ticket,
    required String busId,
    required String travelDate,
    required String passengerName,
    required String passengerPhone,
    required String passengerEmail,
    required int discountAmount,
    String? couponCode,
  }) async {
    final uid = currentUid;
    if (uid == null) return;

    final seatDocRef = _tripSeatsRef.doc('${busId}_$travelDate');
    final bookingDocRef = _bookingsRef.doc(ticket.bookingId);

    await _db.runTransaction((tx) async {
      final seatSnap = await tx.get(seatDocRef);
      final existing = <int>{};
      final rawSeats = seatSnap.data()?['bookedSeats'];
      if (rawSeats is List) {
        existing.addAll(rawSeats.whereType<num>().map((n) => n.toInt()));
      }

      final conflicts = ticket.seats.where(existing.contains).toList();
      if (conflicts.isNotEmpty) {
        throw SeatAlreadyBookedException(
          'Seat(s) ${conflicts.join(', ')} already booked. Please pick another seat.',
        );
      }

      final updatedSeats = {...existing, ...ticket.seats}.toList()..sort();
      tx.set(seatDocRef, {
        'busId': busId,
        'travelDate': travelDate,
        'bookedSeats': updatedSeats,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (couponCode != null && couponCode.isNotEmpty) {
        tx.update(_usersRef.doc(uid), {
          'couponUsage.$couponCode': FieldValue.increment(1),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      tx.set(bookingDocRef, {
        'bookingId': ticket.bookingId,
        'userId': uid,
        'busId': busId,
        'busName': ticket.busName,
        'route': ticket.route,
        'travelDate': travelDate,
        'departureTime': ticket.departureTime,
        'arrivalTime': ticket.arrivalTime,
        'seats': ticket.seats,
        'passengerName': passengerName,
        'passengerPhone': passengerPhone,
        'passengerEmail': passengerEmail,
        'totalAmount': ticket.totalAmount,
        'discountAmount': discountAmount,
        'couponCode': couponCode,
        'currency': ticket.currency,
        'paymentMethod': ticket.paymentMethod,
        'status': 'confirmed',
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<List<BookedTicket>> fetchUserBookings() async {
    final uid = currentUid;
    if (uid == null) return const [];
    final snapshot = await _bookingsRef.where('userId', isEqualTo: uid).get();
    final list = snapshot.docs
        .map((doc) => BookedTicket.fromJson(doc.data()))
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<void> deleteBooking(String bookingId) async {
    if (currentUid == null) return;
    await _bookingsRef.doc(bookingId).delete();
  }

  Future<List<BusReview>> fetchBusReviews(String busId) async {
    final snapshot = await _busesRef
        .doc(busId)
        .collection(ApiEndpoints.firebaseCollectionReviews)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => BusReview.fromFirestore(doc.data()))
        .toList();
  }

  Future<void> addBusReview({
    required String busId,
    required BusReview review,
  }) async {
    await _busesRef
        .doc(busId)
        .collection(ApiEndpoints.firebaseCollectionReviews)
        .add(review.toFirestore(userId: currentUid));
  }

  Stream<List<NotificationModel>> watchNotifications() {
    final uid = currentUid;
    return _noticesRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map(
                (doc) => NotificationModel.fromFirestore(
                  doc.id,
                  doc.data(),
                  currentUid: uid,
                ),
              )
              .where((n) => n.targetUserId == null || n.targetUserId == uid)
              .toList(),
        );
  }

  /// Marks the given [notificationIds] as read by the current user in Firestore.
  Future<void> markNotificationsAsRead(List<String> notificationIds) async {
    final uid = currentUid;
    if (uid == null || notificationIds.isEmpty) return;
    final batch = _db.batch();
    for (final id in notificationIds) {
      batch.update(_noticesRef.doc(id), {
        'readBy': FieldValue.arrayUnion([uid]),
      });
    }
    await batch.commit();
  }

  Future<({Map<String, int> usage, bool newUserCouponBlocked})>
      _fetchUserCouponState() async {
    final uid = currentUid;
    if (uid == null) {
      return (usage: const <String, int>{}, newUserCouponBlocked: false);
    }
    final snap = await _usersRef.doc(uid).get();
    final data = snap.data();
    final blocked = data?['newUserCouponBlocked'] == true;
    final raw = data?['couponUsage'];
    final usage = raw is Map
        ? raw.map((k, v) => MapEntry('$k', (v as num?)?.toInt() ?? 0))
        : const <String, int>{};
    return (usage: usage, newUserCouponBlocked: blocked);
  }

  bool _isNewUserCoupon(String code, Map<String, dynamic> data) {
    if (data['isNewUserOnly'] == true ||
        data['newUserOnly'] == true ||
        data['forNewUsers'] == true ||
        data['type'] == 'new_user') {
      return true;
    }
    return code.contains('WELCOME') ||
        code.contains('NEWUSER') ||
        code.contains('NEW_USER');
  }

  /// Validates an active, non-expired coupon respecting per-user usage limit.
  Future<({String code, String discountType, int discountValue})?>
      fetchActiveCoupon(String code) async {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) return null;
    final snap = await _couponsRef
        .where('code', isEqualTo: normalized)
        .where('isActive', isEqualTo: true)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    final data = snap.docs.first.data();
    final expiresAt = data['expiresAt'];
    if (expiresAt is Timestamp && expiresAt.toDate().isBefore(DateTime.now())) {
      return null;
    }
    final state = await _fetchUserCouponState();
    if (state.newUserCouponBlocked && _isNewUserCoupon(normalized, data)) {
      return null;
    }
    final perUserLimit = ((data['perUserLimit'] ??
                data['userLimit'] ??
                data['maxUsesPerUser']) as num?)
            ?.toInt() ??
        0;
    if (perUserLimit > 0 && (state.usage[normalized] ?? 0) >= perUserLimit) {
      return null;
    }
    return (
      code: (data['code'] as String?) ?? normalized,
      discountType: (data['discountType'] as String?) ?? 'percent',
      discountValue: (data['discountValue'] as num?)?.toInt() ?? 0,
    );
  }

  /// Fetches all active, non-expired, unused coupons from Firestore `coupons`.
  Future<
    List<
      ({
        String code,
        String discountType,
        int discountValue,
        DateTime? expiresAt,
        int minSpend,
        String validRoutes,
        bool isNewUserOnly,
        String description,
      })
    >
  >
  fetchActiveCoupons() async {
    final snap = await _couponsRef.where('isActive', isEqualTo: true).get();
    final state = await _fetchUserCouponState();
    return _mapAvailableCoupons(snap.docs, state);
  }

  /// Streams active, non-expired, unused coupons in real time.
  Stream<
    List<
      ({
        String code,
        String discountType,
        int discountValue,
        DateTime? expiresAt,
        int minSpend,
        String validRoutes,
        bool isNewUserOnly,
        String description,
      })
    >
  >
  watchActiveCoupons() {
    return _couponsRef.where('isActive', isEqualTo: true).snapshots().asyncMap(
      (snap) async {
        final state = await _fetchUserCouponState();
        return _mapAvailableCoupons(snap.docs, state);
      },
    );
  }

  List<
    ({
      String code,
      String discountType,
      int discountValue,
      DateTime? expiresAt,
      int minSpend,
      String validRoutes,
      bool isNewUserOnly,
      String description,
    })
  >
  _mapAvailableCoupons(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
    ({Map<String, int> usage, bool newUserCouponBlocked}) state,
  ) {
    final now = DateTime.now();
    final items =
        <
          ({
            String code,
            String discountType,
            int discountValue,
            DateTime? expiresAt,
            int minSpend,
            String validRoutes,
            bool isNewUserOnly,
            String description,
          })
        >[];
    for (final doc in docs) {
      final data = doc.data();
      final rawExp = data['expiresAt'];
      final expiresAt = rawExp is Timestamp ? rawExp.toDate() : null;
      if (expiresAt != null && expiresAt.isBefore(now)) continue;
      final code = ((data['code'] as String?) ?? doc.id).trim().toUpperCase();
      if (code.isEmpty) continue;
      final isNewUser = _isNewUserCoupon(code, data);
      if (state.newUserCouponBlocked && isNewUser) continue;
      final limit = ((data['perUserLimit'] ??
                  data['userLimit'] ??
                  data['maxUsesPerUser']) as num?)
              ?.toInt() ??
          0;
      if (limit > 0 && (state.usage[code] ?? 0) >= limit) continue;
      final minSpend = ((data['minSpend'] ??
                  data['minAmount'] ??
                  data['minimumSpend']) as num?)
              ?.toInt() ??
          0;
      final validRoutes =
          ((data['validRoutes'] ?? data['routes'] ?? data['applicableRoutes'])
                  as String?)
              ?.trim() ??
          '';
      final description =
          ((data['description'] ?? data['subtitle']) as String?)?.trim() ?? '';
      items.add((
        code: code,
        discountType: (data['discountType'] as String?) ?? 'percent',
        discountValue: (data['discountValue'] as num?)?.toInt() ?? 0,
        expiresAt: expiresAt,
        minSpend: minSpend,
        validRoutes: validRoutes.isEmpty ? 'All routes' : validRoutes,
        isNewUserOnly: isNewUser,
        description: description,
      ));
    }
    return items;
  }

  /// Streams active counter support entries from `counter_support`.
  Stream<List<CounterSupportModel>> watchActiveCounterSupports() {
    return _counterSupportRef
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snap) {
          final list = snap.docs
              .map((doc) => CounterSupportModel.fromFirestore(doc.id, doc.data()))
              .where((c) => c.isActive)
              .toList();
          list.sort(
            (a, b) => a.counterName.toLowerCase().compareTo(
              b.counterName.toLowerCase(),
            ),
          );
          return list;
        });
  }

  /// Streams active payment methods configured by admin in Firestore.
  Stream<List<PaymentMethodModel>> watchPaymentMethods() {
    return _paymentMethodsRef.snapshots().asyncMap((snap) async {
      final list = _parsePaymentMethodDocs(snap.docs);
      if (list.isNotEmpty || snap.docs.isNotEmpty) return list;

      final settingsDoc = await _db
          .collection(ApiEndpoints.firebaseCollectionSettings)
          .doc(ApiEndpoints.firebaseDocPaymentMethods)
          .get();
      final data = settingsDoc.data();
      if (data == null) return const <PaymentMethodModel>[];
      return _parsePaymentMethodMap(settingsDoc.id, data);
    });
  }

  List<PaymentMethodModel> _parsePaymentMethodDocs(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final list = <PaymentMethodModel>[];
    for (final doc in docs) {
      list.addAll(_parsePaymentMethodMap(doc.id, doc.data()));
    }
    list.sort((a, b) => a.order.compareTo(b.order));
    return list;
  }

  List<PaymentMethodModel> _parsePaymentMethodMap(
    String docId,
    Map<String, dynamic> data,
  ) {
    final list = <PaymentMethodModel>[];
    for (final listKey in const [
      'wallets',
      'gateways',
      'methods',
      'paymentMethods',
      'items',
    ]) {
      final rawList = data[listKey];
      if (rawList is! List) continue;
      for (var i = 0; i < rawList.length; i++) {
        final item = rawList[i];
        if (item is Map) {
          final map = Map<String, dynamic>.from(item);
          if (!PaymentMethodModel.isActiveData(map)) continue;
          final id =
              (map['id'] ??
                      map['mid'] ??
                      map['key'] ??
                      map['type'] ??
                      map['name'] ??
                      '${listKey}_$i')
                  .toString()
                  .trim();
          list.add(PaymentMethodModel.fromFirestore(id, map));
        }
      }
    }
    if (list.isNotEmpty) return list;

    final hasExplicitName =
        data['name'] != null ||
        data['title'] != null ||
        data['label'] != null ||
        data['displayName'] != null ||
        data['methodName'] != null;

    if ((docId == 'default' || docId == ApiEndpoints.firebaseDocPaymentMethods) &&
        !hasExplicitName) {
      final list = <PaymentMethodModel>[];
      var order = 0;
      for (final entry in data.entries) {
        final key = entry.key;
        if (const {
          'updatedAt',
          'createdAt',
          'updatedBy',
          'isActive',
          'enabled',
          'active',
        }.contains(key)) {
          continue;
        }
        final val = entry.value;
        if (val is bool) {
          if (!val) continue;
          list.add(
            PaymentMethodModel(
              id: key,
              name: PaymentMethodModel.prettyName(key),
              type: key,
              order: order++,
            ),
          );
        } else if (val is Map) {
          final map = Map<String, dynamic>.from(val);
          if (!PaymentMethodModel.isActiveData(map)) continue;
          list.add(PaymentMethodModel.fromFirestore(key, map));
        }
      }
      return list;
    }

    if (!PaymentMethodModel.isActiveData(data)) {
      return const <PaymentMethodModel>[];
    }
    return [PaymentMethodModel.fromFirestore(docId, data)];
  }
}
