import 'bi.dart';

enum NotificationKind { reminder, message, review, promo, request, payout, license }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.time,
    required this.isRead,
    this.createdAt,
  });

  final DateTime? createdAt;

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
        createdAt: createdAt,
      );

  /// From `GET /api/notifications`:
  /// `{ id, kind, titleAr, titleEn, bodyAr, bodyEn, isRead, createdAt }`.
  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final createdAt = DateTime.tryParse(json['createdAt'] as String? ?? '')?.toLocal();
    final time = createdAt == null ? const Bi('', '') : _relativeTime(createdAt);
    return AppNotification(
      id: json['id'] as String? ?? '',
      kind: _kindFrom(json['kind'] as String? ?? ''),
      title: Bi(json['titleAr'] as String? ?? '', json['titleEn'] as String? ?? ''),
      body: Bi(json['bodyAr'] as String? ?? '', json['bodyEn'] as String? ?? ''),
      time: time,
      isRead: json['isRead'] as bool? ?? false,
      createdAt: createdAt,
    );
  }

  static NotificationKind _kindFrom(String backendKind) => switch (backendKind) {
        'MESSAGE' => NotificationKind.message,
        'REVIEW' => NotificationKind.review,
        'PROMO' => NotificationKind.promo,
        'REQUEST' => NotificationKind.request,
        'PAYOUT' => NotificationKind.payout,
        'LICENSE' => NotificationKind.license,
        _ => NotificationKind.reminder,
      };

  static Bi _relativeTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inDays >= 1) return Bi('قبل ${diff.inDays} يوم', '${diff.inDays}d ago');
    if (diff.inHours >= 1) return Bi('قبل ${diff.inHours} ساعة', '${diff.inHours}h ago');
    if (diff.inMinutes >= 1) return Bi('قبل ${diff.inMinutes} دقيقة', '${diff.inMinutes}m ago');
    return const Bi('الآن', 'now');
  }
}
