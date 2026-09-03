/// A notification in the provider (therapist) app's notifications list.
/// Kept distinct from [AppNotification] (patient side, lib/models/notification.dart)
/// since the two shapes' fields differ (this one is Ar/En string pairs,
/// not Bi-based) and their kinds don't overlap.
class ProviderNotification {
  final String glyphAr;
  final String glyphEn;
  final String titleAr;
  final String titleEn;
  final String bodyAr;
  final String bodyEn;
  final String whenAr;
  final String whenEn;
  final bool unread;

  const ProviderNotification({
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
