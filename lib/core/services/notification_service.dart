import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/notification_model.dart';

/// Manages notifications and their unread indicator state.
class NotificationService {
  static const String _readIdsKey = 'read_notification_ids';

  final ValueNotifier<bool> hasUnread = ValueNotifier<bool>(false);
  bool _hasExplicitUpdate = false;

  final List<NotificationModel> _items = [
    const NotificationModel(
      id: 'notice_1',
      titleEn: 'Special 10% Discount!',
      titleBn: 'বিশেষ ১০% ছাড়!',
      messageEn:
          'Use coupon code RAIBUS10 at checkout to get 10% off on your next trip.',
      messageBn:
          'আপনার পরবর্তী যাত্রায় ১০% ছাড় পেতে পেমেন্টের সময় RAIBUS10 কুপন কোড ব্যবহার করুন।',
      timeEn: 'Just now',
      timeBn: 'এইমাত্র',
    ),
    const NotificationModel(
      id: 'notice_2',
      titleEn: 'Updated Boarding Schedule',
      titleBn: 'বোর্ডিং সময়সূচি আপডেট',
      messageEn:
          'Please arrive at Gabtoli Terminal at least 20 minutes before departure.',
      messageBn:
          'অনুগ্রহ করে যাত্রা শুরুর অন্তত ২০ মিনিট আগে গাবতলী টার্মিনালে উপস্থিত থাকুন।',
      timeEn: '2 hours ago',
      timeBn: '২ ঘণ্টা আগে',
    ),
  ];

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
