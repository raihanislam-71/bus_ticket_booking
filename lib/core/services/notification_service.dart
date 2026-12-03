import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/notification_model.dart';
import 'firestore_service.dart';

/// Manages admin notifications from Firestore and their unread indicator state.
class NotificationService {
  static const String _readIdsKey = 'read_notification_ids';

  final ValueNotifier<bool> hasUnread = ValueNotifier<bool>(false);
  final List<NotificationModel> _items = [];
  StreamSubscription<User?>? _authSub;
  StreamSubscription<List<NotificationModel>>? _subscription;

  NotificationService() {
    _watchAuthAndNotifications();
  }

  List<NotificationModel> get items => List.unmodifiable(_items);

  void _watchAuthAndNotifications() {
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user == null) {
        _subscription?.cancel();
        _subscription = null;
        _items.clear();
        hasUnread.value = false;
        return;
      }
      _listenToAdminNotifications();
    });
  }

  void _listenToAdminNotifications() {
    if (!Get.isRegistered<FirestoreService>()) return;
    _subscription?.cancel();
    _subscription = Get.find<FirestoreService>()
        .watchNotifications()
        .listen((remoteItems) async {
      _items
        ..clear()
        ..addAll(remoteItems);
      await _syncReadState();
    }, onError: (_) {});
  }

  Future<void> _syncReadState() async {
    final prefs = await SharedPreferences.getInstance();
    final readIds = (prefs.getStringList(_readIdsKey) ?? const []).toSet();
    for (var i = 0; i < _items.length; i++) {
      if (readIds.contains(_items[i].id)) {
        _items[i] = _items[i].copyWith(isRead: true);
      }
    }
    hasUnread.value = _items.any((item) => !item.isRead);
  }

  Future<void> markAllAsRead() async {
    final unreadIds = _items
        .where((item) => !item.isRead)
        .map((item) => item.id)
        .toList();
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(isRead: true);
    }
    hasUnread.value = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _readIdsKey,
      _items.map((item) => item.id).toList(),
    );
    if (unreadIds.isNotEmpty && Get.isRegistered<FirestoreService>()) {
      try {
        await Get.find<FirestoreService>().markNotificationsAsRead(unreadIds);
      } on Exception {
        // Local read state is already saved if offline.
      }
    }
  }

  void addNotification(NotificationModel item) {
    _items.insert(0, item);
    if (!item.isRead) {
      hasUnread.value = true;
    }
  }

  void dispose() {
    _authSub?.cancel();
    _subscription?.cancel();
  }
}
