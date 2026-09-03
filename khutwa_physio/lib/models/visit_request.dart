/// An incoming visit request awaiting accept/decline (provider side).
class VisitRequest {
  final int key;
  final String initialsAr;
  final String initialsEn;
  final String nameAr;
  final String nameEn;
  final String conditionAr;
  final String conditionEn;
  final String whenAr;
  final String whenEn;
  final String whereAr;
  final String whereEn;
  final int fee;
  final String expiresAr;
  final String expiresEn;

  const VisitRequest({
    required this.key,
    required this.initialsAr,
    required this.initialsEn,
    required this.nameAr,
    required this.nameEn,
    required this.conditionAr,
    required this.conditionEn,
    required this.whenAr,
    required this.whenEn,
    required this.whereAr,
    required this.whereEn,
    required this.fee,
    required this.expiresAr,
    required this.expiresEn,
  });
}
