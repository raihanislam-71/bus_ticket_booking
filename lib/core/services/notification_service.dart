import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/notification_model.dart';
import 'firestore_service.dart';
import 'local_notification_service.dart';

/// Manages admin notifications, coupon alerts, and unread badge states.
class NotificationService {
  static const String _readIdsKey = 'read_notification_ids';
  static const String _seenCouponsKey = 'seen_coupon_codes';
  static const String _pushedCouponsKey = 'pushed_coupon_codes';

  final ValueNotifier<bool> hasUnread = ValueNotifier<bool>(false);
  final ValueNotifier<bool> hasUnreadCoupons = ValueNotifier<bool>(false);
  final List<NotificationModel> _adminItems = [];
  final List<NotificationModel> _couponItems = [];
  List<String> _activeCouponCodes = [];
  StreamSubscription<User?>? _authSub;
  StreamSubscription<List<NotificationModel>>? _noticeSub;
  StreamSubscription<dynamic>? _couponSub;

  NotificationService() {
    _watchAuthAndStreams();
  }

  static const Duration _expiryDuration = Duration(days: 7);

  List<NotificationModel> get items {
    final now = DateTime.now();
    final combined = [..._couponItems, ..._adminItems].where((n) {
      if (n.createdAt == null) return true;
      return now.difference(n.createdAt!) < _expiryDuration;
    }).toList();
    combined.sort((a, b) {
      final aTime = a.createdAt ?? now;
      final bTime = b.createdAt ?? now;
      return bTime.compareTo(aTime);
    });
    return List.unmodifiable(combined);
  }

  void _watchAuthAndStreams() {
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user == null) {
        _cancelStreams();
        _adminItems.clear();
        _couponItems.clear();
        _activeCouponCodes = [];
        hasUnread.value = false;
        hasUnreadCoupons.value = false;
        return;
      }
      _listenToAdminNotifications();
      _listenToCoupons();
    });
  }

  void _cancelStreams() {
    _noticeSub?.cancel();
    _couponSub?.cancel();
    _noticeSub = null;
    _couponSub = null;
  }

  void _listenToAdminNotifications() {
    if (!Get.isRegistered<FirestoreService>()) return;
    _noticeSub?.cancel();
    _noticeSub = Get.find<FirestoreService>()
        .watchNotifications()
        .listen((remoteItems) async {
      _adminItems
        ..clear()
        ..addAll(remoteItems);
      await _syncReadState();
    }, onError: (_) {});
  }

  void _listenToCoupons() {
    if (!Get.isRegistered<FirestoreService>()) return;
    _couponSub?.cancel();
    _couponSub = Get.find<FirestoreService>()
        .watchActiveCoupons()
        .listen((coupons) async {
      final prefs = await SharedPreferences.getInstance();
      final seen = (prefs.getStringList(_seenCouponsKey) ?? const []).toSet();
      final pushed =
          (prefs.getStringList(_pushedCouponsKey) ?? const []).toSet();

      _activeCouponCodes = coupons.map((c) => c.code).toList();
      final unseen = coupons.where((c) => !seen.contains(c.code)).toList();
      hasUnreadCoupons.value = unseen.isNotEmpty;

      _couponItems
        ..clear()
        ..addAll(coupons.map(_toCouponNotification));
      await _syncReadState();

      for (final c in unseen) {
        if (pushed.contains(c.code)) continue;
        pushed.add(c.code);
        final discountText = c.discountType == 'fixed'
            ? '৳${c.discountValue}'
            : '${c.discountValue}%';
        if (Get.isRegistered<LocalNotificationService>()) {
          await Get.find<LocalNotificationService>().showCouponNotification(
            title: 'new_coupon_title'.tr,
            body: 'new_coupon_body'.trParams({
              'code': c.code,
              'discount': discountText,
            }),
          );
        }
      }
      await prefs.setStringList(_pushedCouponsKey, pushed.toList());
    }, onError: (_) {});
  }

  NotificationModel _toCouponNotification(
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
        c,
  ) {
    final discount = c.discountType == 'fixed'
        ? '৳${c.discountValue}'
        : '${c.discountValue}%';
    return NotificationModel(
      id: 'coupon_${c.code}',
      titleEn: 'New Coupon: ${c.code}',
      titleBn: 'নতুন কুপন: ${c.code}',
      messageEn: 'Use code ${c.code} to get $discount off on your next trip.',
      messageBn:
          'পরবর্তী যাত্রায় $discount ছাড় পেতে ${c.code} কোড ব্যবহার করুন।',
      timeEn: 'Active',
      timeBn: 'সক্রিয়',
      isCoupon: true,
    );
  }

  Future<void> markCouponsAsSeen() async {
    hasUnreadCoupons.value = false;
    final prefs = await SharedPreferences.getInstance();
    final seen = (prefs.getStringList(_seenCouponsKey) ?? const []).toSet()
      ..addAll(_activeCouponCodes);
    await prefs.setStringList(_seenCouponsKey, seen.toList());
  }

  Future<void> _syncReadState() async {
    final prefs = await SharedPreferences.getInstance();
    final readIds = (prefs.getStringList(_readIdsKey) ?? const []).toSet();
    for (var i = 0; i < _adminItems.length; i++) {
      if (readIds.contains(_adminItems[i].id)) {
        _adminItems[i] = _adminItems[i].copyWith(isRead: true);
      }
    }
    for (var i = 0; i < _couponItems.length; i++) {
      if (readIds.contains(_couponItems[i].id)) {
        _couponItems[i] = _couponItems[i].copyWith(isRead: true);
      }
    }
    hasUnread.value = items.any((item) => !item.isRead);
  }

  Future<void> markAllAsRead() async {
    final unreadAdminIds = _adminItems
        .where((item) => !item.isRead)
        .map((item) => item.id)
        .toList();
    for (var i = 0; i < _adminItems.length; i++) {
      _adminItems[i] = _adminItems[i].copyWith(isRead: true);
    }
    for (var i = 0; i < _couponItems.length; i++) {
      _couponItems[i] = _couponItems[i].copyWith(isRead: true);
    }
    hasUnread.value = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _readIdsKey,
      items.map((item) => item.id).toList(),
    );
    if (unreadAdminIds.isNotEmpty && Get.isRegistered<FirestoreService>()) {
      try {
        await Get.find<FirestoreService>().markNotificationsAsRead(
          unreadAdminIds,
        );
      } on Exception {
        // Local read state is already saved if offline.
      }
    }
  }

  void addNotification(NotificationModel item) {
    _adminItems.insert(0, item);
    if (!item.isRead) {
      hasUnread.value = true;
    }
  }

  void dispose() {
    _authSub?.cancel();
    _cancelStreams();
  }
}
