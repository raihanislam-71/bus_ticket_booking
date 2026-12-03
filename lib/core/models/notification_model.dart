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
    );
  }

  factory NotificationModel.fromFirestore(
    String id,
    Map<String, dynamic> data, {
    String? currentUid,
  }) {
    final createdAt = data['createdAt'];
    String fallbackTime = '';
    if (createdAt is Timestamp) {
      final dt = createdAt.toDate();
      fallbackTime = '${dt.day}/${dt.month}/${dt.year}';
    }
    final titleEn =
        (data['titleEn'] as String?) ?? (data['title'] as String?) ?? '';
    final messageEn =
        (data['messageEn'] as String?) ?? (data['message'] as String?) ?? '';
    final readByRaw = data['readBy'];
    final readByList = readByRaw is List
        ? readByRaw.whereType<String>().toList()
        : const <String>[];

    return NotificationModel(
      id: (data['id'] as String?) ?? id,
      titleEn: titleEn,
      titleBn: (data['titleBn'] as String?) ?? titleEn,
      messageEn: messageEn,
      messageBn: (data['messageBn'] as String?) ?? messageEn,
      timeEn: (data['timeEn'] as String?) ?? fallbackTime,
      timeBn: (data['timeBn'] as String?) ?? fallbackTime,
      targetUserId: data['targetUserId'] as String?,
      readBy: readByList,
      isRead: currentUid != null && readByList.contains(currentUid),
    );
  }
}
