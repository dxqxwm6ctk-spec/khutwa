import 'bi.dart';

enum NotificationKind { reminder, message, review, promo }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.time,
    required this.isRead,
  });

  final String id;
  final NotificationKind kind;
  final Bi title;
  final Bi body;
  final Bi time;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        kind: kind,
        title: title,
        body: body,
        time: time,
        isRead: isRead ?? this.isRead,
      );
}
