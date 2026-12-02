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
    this.isRead = false,
  });

  final String id;
  final String titleEn;
  final String titleBn;
  final String messageEn;
  final String messageBn;
  final String timeEn;
  final String timeBn;
  final bool isRead;

  String get title => AppTranslator.isBangla ? titleBn : titleEn;
  String get message => AppTranslator.isBangla ? messageBn : messageEn;
  String get timeLabel => AppTranslator.isBangla ? timeBn : timeEn;

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      titleEn: titleEn,
      titleBn: titleBn,
      messageEn: messageEn,
      messageBn: messageBn,
      timeEn: timeEn,
      timeBn: timeBn,
      isRead: isRead ?? this.isRead,
    );
  }
}
