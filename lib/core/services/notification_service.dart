import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/notification_model.dart';

/// Manages notifications and their unread indicator state.
class NotificationService {
  static const String _readIdsKey = 'read_notification_ids';

  final ValueNotifier<bool> hasUnread = ValueNotifier<bool>(false);
  bool _hasExplicitUpdate = false;

  final List<NotificationModel> _items = [];

  NotificationService() {
    _syncReadState();
  }

  List<NotificationModel> get items => List.unmodifiable(_items);

  Future<void> _syncReadState() async {
    final prefs = await SharedPreferences.getInstance();
    if (_hasExplicitUpdate) return;
    final readIds = (prefs.getStringList(_readIdsKey) ?? const []).toSet();
    for (var i = 0; i < _items.length; i++) {
      if (readIds.contains(_items[i].id)) {
        _items[i] = _items[i].copyWith(isRead: true);
      }
    }
    hasUnread.value = _items.any((item) => !item.isRead);
  }

  Future<void> markAllAsRead() async {
    _hasExplicitUpdate = true;
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(isRead: true);
    }
    hasUnread.value = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _readIdsKey,
      _items.map((item) => item.id).toList(),
    );
  }

  void addNotification(NotificationModel item) {
    _hasExplicitUpdate = true;
    _items.insert(0, item);
    if (!item.isRead) {
      hasUnread.value = true;
    }
  }
}
