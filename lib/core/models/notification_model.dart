import 'package:cloud_firestore/cloud_firestore.dart';

import '../localization/app_translator.dart';

/// Represents a notification or announcement sent by the admin.
class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.titleEn,
    required this.titleBn,
    required this.messageEn,
    required this.messageBn,
    required this.timeEn,
    required this.timeBn,
    this.targetUserId,
    this.readBy = const [],
    this.isRead = false,
    this.createdAt,
    this.isCoupon = false,
  });

  final String id;
  final String titleEn;
  final String titleBn;
  final String messageEn;
  final String messageBn;
  final String timeEn;
  final String timeBn;
  final String? targetUserId;
  final List<String> readBy;
  final bool isRead;
  final DateTime? createdAt;
  final bool isCoupon;

  String get title => AppTranslator.isBangla ? titleBn : titleEn;
  String get message => AppTranslator.isBangla ? messageBn : messageEn;
  String get timeLabel => AppTranslator.isBangla ? timeBn : timeEn;

  NotificationModel copyWith({bool? isRead, List<String>? readBy}) {
    return NotificationModel(
      id: id,
      titleEn: titleEn,
      titleBn: titleBn,
      messageEn: messageEn,
      messageBn: messageBn,
      timeEn: timeEn,
      timeBn: timeBn,
      targetUserId: targetUserId,
      readBy: readBy ?? this.readBy,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
      isCoupon: isCoupon,
    );
  }

  factory NotificationModel.fromFirestore(
    String id,
    Map<String, dynamic> data, {
    String? currentUid,
  }) {
    final rawCreatedAt = data['createdAt'];
    DateTime? createdAtDate;
    String fallbackTime = '';
    if (rawCreatedAt is Timestamp) {
      createdAtDate = rawCreatedAt.toDate();
      fallbackTime =
          '${createdAtDate.day}/${createdAtDate.month}/${createdAtDate.year}';
    }
    final titleEn =
        (data['titleEn'] as String?) ?? (data['title'] as String?) ?? '';
    final messageEn =
        (data['messageEn'] as String?) ?? (data['message'] as String?) ?? '';
    final readByRaw = data['readBy'];
    final readByList = readByRaw is List
        ? readByRaw.whereType<String>().toList()
        : const <String>[];
    final resolvedId = (data['id'] as String?) ?? id;
    final isCoupon =
        data['isCoupon'] == true ||
        (data['type']?.toString().toLowerCase() == 'coupon') ||
        resolvedId.startsWith('coupon_') ||
        titleEn.toLowerCase().contains('coupon') ||
        messageEn.toLowerCase().contains('coupon');

    return NotificationModel(
      id: resolvedId,
      titleEn: titleEn,
      titleBn: (data['titleBn'] as String?) ?? titleEn,
      messageEn: messageEn,
      messageBn: (data['messageBn'] as String?) ?? messageEn,
      timeEn: (data['timeEn'] as String?) ?? fallbackTime,
      timeBn: (data['timeBn'] as String?) ?? fallbackTime,
      targetUserId: data['targetUserId'] as String?,
      readBy: readByList,
      isRead: currentUid != null && readByList.contains(currentUid),
      createdAt: createdAtDate,
      isCoupon: isCoupon,
    );
  }
}
