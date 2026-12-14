import 'package:cloud_firestore/cloud_firestore.dart';

/// Parsed eligibility rules and metadata for a Firestore coupon document.
class CouponRule {
  const CouponRule({
    required this.docId,
    required this.code,
    required this.name,
    required this.discountType,
    required this.discountValue,
    required this.createdAt,
    required this.expiresAt,
    required this.minSpend,
    required this.minSeats,
    required this.validRoutes,
    required this.coachClass,
    required this.isNewUserOnly,
    required this.perUserLimit,
    required this.globalLimit,
    required this.claimedCount,
    required this.claimedBy,
    required this.description,
  });

  final String docId;
  final String code;
  final String name;
  final String discountType;
  final int discountValue;
  final DateTime? createdAt;
  final DateTime? expiresAt;
  final int minSpend;
  final int minSeats;
  final String validRoutes;
  final String coachClass;
  final bool isNewUserOnly;
  final int perUserLimit;
  final int globalLimit;
  final int claimedCount;
  final List<String> claimedBy;
  final String description;

  /// Parses a Firestore `coupons` document into a [CouponRule].
  factory CouponRule.fromMap(String docId, Map<String, dynamic> data) {
    final code = ((data['code'] as String?) ?? docId).trim().toUpperCase();
    final name =
        ((data['campaign'] ?? data['name'] ?? data['title']) as String?)
                ?.trim() ??
            '';
    final rawCreated = data['createdAt'] ?? data['startDateTime'];
    final createdAt = rawCreated is Timestamp ? rawCreated.toDate() : null;
    final rawExp = data['expiresAt'] ?? data['endDateTime'];
    final expiresAt = rawExp is Timestamp ? rawExp.toDate() : null;

    final minSpend = (data['minSpend'] as num?)?.toInt() ?? 0;
    final minSeats = (data['minSeats'] as num?)?.toInt() ?? 0;
    final perUserLimit =
        ((data['userLimit'] ?? data['perUserLimit']) as num?)?.toInt() ?? 0;
    final globalLimit = (data['totalLimit'] as num?)?.toInt() ?? 0;
    final rawClaimedBy = data['claimedBy'];
    final claimedBy = rawClaimedBy is List
        ? rawClaimedBy.map((e) => '$e').where((e) => e.isNotEmpty).toList()
        : const <String>[];
    final claimedCount =
        (data['claimedCount'] as num?)?.toInt() ?? claimedBy.length;

    final validRoutes = _readStringOrList(data['route'] ?? data['validRoutes']);
    final coachClass = _readStringOrList(data['coachClass']);

    return CouponRule(
      docId: docId,
      code: code,
      name: name,
      discountType: (data['discountType'] as String?) ?? 'percent',
      discountValue: (data['discountValue'] as num?)?.toInt() ?? 0,
      createdAt: createdAt,
      expiresAt: expiresAt,
      minSpend: minSpend < 0 ? 0 : minSpend,
      minSeats: minSeats < 0 ? 0 : minSeats,
      validRoutes: validRoutes.isEmpty ? 'All Routes' : validRoutes,
      coachClass: coachClass.isEmpty ? 'All Coaches' : coachClass,
      isNewUserOnly: _parseIsNewUser(code, data),
      perUserLimit: perUserLimit < 0 ? 0 : perUserLimit,
      globalLimit: globalLimit < 0 ? 0 : globalLimit,
      claimedCount: claimedCount < 0 ? 0 : claimedCount,
      claimedBy: claimedBy,
      description:
          ((data['description'] ?? data['subtitle']) as String?)?.trim() ?? '',
    );
  }

  /// Whether [uid] has already claimed this coupon.
  bool isClaimedBy(String? uid) =>
      uid != null && uid.isNotEmpty && claimedBy.contains(uid);

  /// Whether the coupon still has remaining claim slots or was already claimed by [uid].
  bool hasClaimCapacityFor(String? uid) {
    if (globalLimit <= 0) return true;
    if (isClaimedBy(uid)) return true;
    return claimedCount < globalLimit;
  }

  /// Checks whether [uid] has unlocked this coupon (`minSeats`, limits, expiry).
  bool isUnlockedForUser({
    required String? uid,
    required int maxSingleBookingSeats,
    required Map<String, int> usage,
    required bool newUserCouponBlocked,
  }) {
    if (expiresAt != null && expiresAt!.isBefore(DateTime.now())) {
      return false;
    }
    if (newUserCouponBlocked && isNewUserOnly) {
      return false;
    }
    if (perUserLimit > 0 && (usage[code] ?? 0) >= perUserLimit) {
      return false;
    }
    if (!hasClaimCapacityFor(uid)) {
      return false;
    }
    if (minSeats > 0 &&
        maxSingleBookingSeats < minSeats &&
        !isClaimedBy(uid)) {
      return false;
    }
    return true;
  }

  /// Validates checkout conditions (`minSpend`, `validRoutes`, `coachClass`).
  /// Returns `null` when valid, or an error message key + params when invalid.
  ({String key, Map<String, String> params})? validateCheckout({
    required int subtotal,
    required String busRoute,
    required String busCategory,
  }) {
    if (minSpend > 0 && subtotal < minSpend) {
      return (
        key: 'coupon_min_spend_error',
        params: {'amount': '$minSpend'},
      );
    }
    if (!_matchesRoute(busRoute)) {
      return (
        key: 'coupon_route_error',
        params: {'route': validRoutes},
      );
    }
    if (!_matchesCoach(busCategory)) {
      return (
        key: 'coupon_coach_error',
        params: {'coach': coachClass},
      );
    }
    return null;
  }

  bool _matchesRoute(String busRoute) {
    final normRule = _normalizeRoute(validRoutes);
    if (normRule.isEmpty || normRule == 'all' || normRule == 'all routes') {
      return true;
    }
    final normBus = _normalizeRoute(busRoute);
    if (normBus.isEmpty) return false;
    final allowed =
        normRule.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty);
    return allowed.any((r) => r == normBus);
  }

  bool _matchesCoach(String busCategory) {
    final normRule = _normalizeCoach(coachClass);
    if (normRule.isEmpty ||
        normRule == 'all' ||
        normRule == 'all coaches' ||
        normRule == 'all coach') {
      return true;
    }
    final normBus = _normalizeCoach(busCategory);
    if (normBus.isEmpty) return false;
    final allowed =
        normRule.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty);
    return allowed.any((c) => c == normBus);
  }

  static String _readStringOrList(dynamic raw) {
    if (raw is String) return raw.trim();
    if (raw is List) {
      return raw.map((e) => '$e'.trim()).where((e) => e.isNotEmpty).join(', ');
    }
    return '';
  }

  static bool _parseIsNewUser(String code, Map<String, dynamic> data) {
    final userRule = (data['userRule'] as String?)?.trim().toLowerCase() ?? '';
    if (data['isNewUserOnly'] == true ||
        data['newUserOnly'] == true ||
        userRule.contains('first-time') ||
        userRule.contains('first time') ||
        userRule.contains('new')) {
      return true;
    }
    return code.contains('WELCOME') ||
        code.contains('NEWUSER') ||
        code.contains('NEW_USER');
  }

  static String _normalizeRoute(String value) {
    return value
        .replaceAll('→', '-')
        .replaceAll('->', '-')
        .replaceAll('–', '-')
        .replaceAll(RegExp(r'\s*-\s*'), ' - ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim()
        .toLowerCase();
  }

  static String _normalizeCoach(String value) {
    return value
        .replaceAll('-', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim()
        .toLowerCase();
  }
}
