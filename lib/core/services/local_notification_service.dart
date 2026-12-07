import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Shows local push notifications on Mobile and Web when a user receives a coupon.
class LocalNotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    try {
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const darwinSettings = DarwinInitializationSettings();
      const settings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
      );
      await _plugin.initialize(settings: settings);
      if (!kIsWeb) {
        await _plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();
      }
      _initialized = true;
    } on Exception {
      // Ignore initialization errors on unsupported platforms/tests.
    }
  }

  Future<void> showCouponNotification({
    required String title,
    required String body,
  }) async {
    try {
      if (!_initialized) await init();
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'rai_bus_coupons',
          'Coupons & Offers',
          channelDescription: 'Notifications for new bus ticket coupons',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      );
      await _plugin.show(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title: title,
        body: body,
        notificationDetails: details,
      );
    } on Exception {
      // Ignore if notification permission is denied or unavailable.
    }
  }
}
