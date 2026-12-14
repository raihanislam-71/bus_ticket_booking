import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../modules/bus_reviews/models/bus_review.dart';
import '../../modules/home/models/bus_model.dart';
import '../../modules/payment/models/payment_method.dart';
import '../../modules/profile/models/counter_support_model.dart';
import '../constants/api_endpoints.dart';
import '../models/booked_ticket.dart';
import '../models/notification_model.dart';
import '../utils/coupon_eligibility_helper.dart';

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

    await _claimEligibleCouponsForBooking(ticket.seats.length);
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

  List<({int seatsCount, DateTime? createdAt})> _extractBookingSummaries(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final list = <({int seatsCount, DateTime? createdAt})>[];
    for (final doc in docs) {
      final data = doc.data();
      if (data['status'] == 'cancelled') continue;
      final raw = data['seats'];
      if (raw is! List || raw.isEmpty) continue;
      final rawCreated = data['createdAt'];
      final createdAt = rawCreated is Timestamp ? rawCreated.toDate() : null;
      list.add((seatsCount: raw.length, createdAt: createdAt));
    }
    return list;
  }

  int _maxSeatsSince(
    List<({int seatsCount, DateTime? createdAt})> bookings,
    DateTime? couponCreatedAt,
  ) {
    var maxSeats = 0;
    for (final b in bookings) {
      if (couponCreatedAt != null &&
          b.createdAt != null &&
          b.createdAt!.isBefore(couponCreatedAt)) {
        continue;
      }
      if (b.seatsCount > maxSeats) maxSeats = b.seatsCount;
    }
    return maxSeats;
  }

  Future<List<({int seatsCount, DateTime? createdAt})>>
      _fetchBookingSummaries() async {
    final uid = currentUid;
    if (uid == null) return const [];
    final snap = await _bookingsRef.where('userId', isEqualTo: uid).get();
    return _extractBookingSummaries(snap.docs);
  }

  Future<
      ({
        Map<String, int> usage,
        bool newUserCouponBlocked,
        List<({int seatsCount, DateTime? createdAt})> bookings,
      })> _fetchUserCouponState({
    List<({int seatsCount, DateTime? createdAt})>? bookingsOverride,
  }) async {
    final uid = currentUid;
    if (uid == null) {
      return (
        usage: const <String, int>{},
        newUserCouponBlocked: false,
        bookings: const <({int seatsCount, DateTime? createdAt})>[],
      );
    }
    final userFuture = _usersRef.doc(uid).get();
    final bookingsFuture = bookingsOverride != null
        ? Future.value(bookingsOverride)
        : _fetchBookingSummaries();
    final snap = await userFuture;
    final bookings = await bookingsFuture;
    final data = snap.data();
    final blocked = data?['newUserCouponBlocked'] == true;
    final raw = data?['couponUsage'];
    final usage = raw is Map
        ? raw.map((k, v) => MapEntry('$k', (v as num?)?.toInt() ?? 0))
        : const <String, int>{};
    return (
      usage: usage,
      newUserCouponBlocked: blocked,
      bookings: bookings,
    );
  }

  Future<void> _claimEligibleCouponsForBooking(int bookingSeatsCount) async {
    final uid = currentUid;
    if (uid == null || bookingSeatsCount <= 0) return;
    try {
      final snap = await _couponsRef.where('isActive', isEqualTo: true).get();
      final now = DateTime.now();
      final state = await _fetchUserCouponState(
        bookingsOverride: [(seatsCount: bookingSeatsCount, createdAt: now)],
      );
      for (final doc in snap.docs) {
        final rule = CouponRule.fromMap(doc.id, doc.data());
        if (rule.code.isEmpty || rule.minSeats <= 0) continue;
        if (bookingSeatsCount < rule.minSeats) continue;
        if (!rule.isUnlockedForUser(
          uid: uid,
          maxSingleBookingSeats: bookingSeatsCount,
          usage: state.usage,
          newUserCouponBlocked: state.newUserCouponBlocked,
        )) {
          continue;
        }
        await _claimCouponIfNeeded(rule, uid);
      }
    } on FirebaseException {
      // Do not fail booking if coupon claim tracking cannot be updated.
    }
  }

  Future<bool> _claimCouponIfNeeded(CouponRule rule, String? uid) async {
    if (uid == null || uid.isEmpty) return false;
    if (rule.isClaimedBy(uid)) return true;
    if (rule.globalLimit <= 0 && rule.minSeats <= 0) return true;
    try {
      return await _db.runTransaction((tx) async {
        final ref = _couponsRef.doc(rule.docId);
        final snap = await tx.get(ref);
        final data = snap.data();
        if (data == null) return false;
        final fresh = CouponRule.fromMap(snap.id, data);
        if (fresh.isClaimedBy(uid)) return true;
        if (fresh.globalLimit > 0 && fresh.claimedCount >= fresh.globalLimit) {
          return false;
        }
        tx.update(ref, {
          'claimedBy': FieldValue.arrayUnion([uid]),
          'claimedCount': FieldValue.increment(1),
        });
        return true;
      });
    } on FirebaseException {
      return rule.hasClaimCapacityFor(uid);
    }
  }

  /// Validates an active, non-expired coupon against user & checkout conditions.
  Future<({CouponRule? coupon, String? errorKey, Map<String, String> errorParams})>
      fetchActiveCoupon(
    String code, {
    required int subtotal,
    required String busRoute,
    required String busCategory,
  }) async {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) {
      return (coupon: null, errorKey: null, errorParams: const <String, String>{});
    }
    final snap = await _couponsRef
        .where('code', isEqualTo: normalized)
        .where('isActive', isEqualTo: true)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) {
      return (coupon: null, errorKey: null, errorParams: const <String, String>{});
    }
    final doc = snap.docs.first;
    final rule = CouponRule.fromMap(doc.id, doc.data());
    final uid = currentUid;
    final state = await _fetchUserCouponState();

    if (rule.expiresAt != null && rule.expiresAt!.isBefore(DateTime.now())) {
      return (coupon: null, errorKey: null, errorParams: const <String, String>{});
    }
    if (state.newUserCouponBlocked && rule.isNewUserOnly) {
      return (coupon: null, errorKey: null, errorParams: const <String, String>{});
    }
    if (rule.perUserLimit > 0 &&
        (state.usage[rule.code] ?? 0) >= rule.perUserLimit) {
      return (coupon: null, errorKey: null, errorParams: const <String, String>{});
    }
    if (!rule.hasClaimCapacityFor(uid)) {
      return (
        coupon: null,
        errorKey: 'coupon_limit_reached_error',
        errorParams: const <String, String>{},
      );
    }
    final maxSeats = _maxSeatsSince(state.bookings, rule.createdAt);
    if (rule.minSeats > 0 &&
        maxSeats < rule.minSeats &&
        !rule.isClaimedBy(uid)) {
      return (
        coupon: null,
        errorKey: 'coupon_min_seats_error',
        errorParams: {'count': '${rule.minSeats}'},
      );
    }
    final checkoutErr = rule.validateCheckout(
      subtotal: subtotal,
      busRoute: busRoute,
      busCategory: busCategory,
    );
    if (checkoutErr != null) {
      return (
        coupon: null,
        errorKey: checkoutErr.key,
        errorParams: checkoutErr.params,
      );
    }
    return (
      coupon: rule,
      errorKey: null,
      errorParams: const <String, String>{},
    );
  }

  /// Fetches all active, non-expired, unlocked coupons from Firestore `coupons`.
  Future<List<CouponRule>> fetchActiveCoupons() async {
    final snap = await _couponsRef.where('isActive', isEqualTo: true).get();
    final state = await _fetchUserCouponState();
    return _mapAvailableCoupons(snap.docs, state);
  }

  /// Streams active, non-expired, unlocked coupons in real time.
  Stream<List<CouponRule>> watchActiveCoupons() {
    final uid = currentUid;
    final controller = StreamController<List<CouponRule>>();
    QuerySnapshot<Map<String, dynamic>>? latestCoupons;
    List<({int seatsCount, DateTime? createdAt})>? latestBookings;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? couponSub;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? bookingSub;

    Future<void> emitIfReady() async {
      final couponsSnap = latestCoupons;
      if (couponsSnap == null || controller.isClosed) return;
      final state = await _fetchUserCouponState(
        bookingsOverride: latestBookings,
      );
      final items = await _mapAvailableCoupons(couponsSnap.docs, state);
      if (!controller.isClosed) {
        controller.add(items);
      }
    }

    controller.onListen = () {
      couponSub = _couponsRef
          .where('isActive', isEqualTo: true)
          .snapshots()
          .listen((snap) {
        latestCoupons = snap;
        emitIfReady();
      }, onError: controller.addError);

      if (uid != null) {
        bookingSub = _bookingsRef
            .where('userId', isEqualTo: uid)
            .snapshots()
            .listen((snap) {
          latestBookings = _extractBookingSummaries(snap.docs);
          emitIfReady();
        }, onError: (_) {});
      } else {
        latestBookings = const [];
      }
    };

    controller.onCancel = () async {
      await couponSub?.cancel();
      await bookingSub?.cancel();
    };

    return controller.stream;
  }

  Future<List<CouponRule>> _mapAvailableCoupons(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
    ({
      Map<String, int> usage,
      bool newUserCouponBlocked,
      List<({int seatsCount, DateTime? createdAt})> bookings,
    }) state,
  ) async {
    final uid = currentUid;
    final items = <CouponRule>[];
    for (final doc in docs) {
      final rule = CouponRule.fromMap(doc.id, doc.data());
      if (rule.code.isEmpty) continue;
      final maxSeats = _maxSeatsSince(state.bookings, rule.createdAt);
      if (!rule.isUnlockedForUser(
        uid: uid,
        maxSingleBookingSeats: maxSeats,
        usage: state.usage,
        newUserCouponBlocked: state.newUserCouponBlocked,
      )) {
        continue;
      }
      if (rule.globalLimit > 0 && !rule.isClaimedBy(uid)) {
        final claimed = await _claimCouponIfNeeded(rule, uid);
        if (!claimed) continue;
      }
      items.add(rule);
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
