enum VisitStatus { enRoute, next, done, confirmed }

/// A scheduled home-visit appointment for the therapist (provider side).
class Visit {
  final int key;
  final String initialsAr;
  final String initialsEn;
  final String nameAr;
  final String nameEn;
  final String conditionAr;
  final String conditionEn;
  final String areaAr;
  final String areaEn;
  final String addressAr;
  final String addressEn;
  final String noteAr;
  final String noteEn;
  final String timeAr;
  final String timeEn;
  final String durAr;
  final String durEn;
  final VisitStatus status;
  final int fee;
  final bool paidCash;
  final int durationMinutes;

  const Visit({
    required this.key,
    required this.initialsAr,
    required this.initialsEn,
    required this.nameAr,
    required this.nameEn,
    required this.conditionAr,
    required this.conditionEn,
    required this.areaAr,
    required this.areaEn,
    required this.addressAr,
    required this.addressEn,
    required this.noteAr,
    required this.noteEn,
    required this.timeAr,
    required this.timeEn,
    required this.durAr,
    required this.durEn,
    required this.status,
    required this.fee,
    required this.paidCash,
    required this.durationMinutes,
  });
}

class VisitFile {
  final String kindAr;
  final String kindEn;
  final String titleAr;
  final String titleEn;
  final String metaAr;
  final String metaEn;
  final bool isImage;

  const VisitFile({
    required this.kindAr,
    required this.kindEn,
    required this.titleAr,
    required this.titleEn,
    required this.metaAr,
    required this.metaEn,
    required this.isImage,
  });
}
