/// A notification in the notifications list.
class NotificationItem {
  final String glyphAr;
  final String glyphEn;
  final String titleAr;
  final String titleEn;
  final String bodyAr;
  final String bodyEn;
  final String whenAr;
  final String whenEn;
  final bool unread;

  const NotificationItem({
    required this.glyphAr,
    required this.glyphEn,
    required this.titleAr,
    required this.titleEn,
    required this.bodyAr,
    required this.bodyEn,
    required this.whenAr,
    required this.whenEn,
    required this.unread,
  });
}
