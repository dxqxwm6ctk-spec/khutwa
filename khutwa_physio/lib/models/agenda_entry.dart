/// One row of the schedule agenda (provider side).
class AgendaEntry {
  final String timeAr;
  final String timeEn;
  final bool isVisit;
  final bool isBlocked;
  final String titleAr;
  final String titleEn;
  final String metaAr;
  final String metaEn;
  final String initialsAr;
  final String initialsEn;

  const AgendaEntry({
    required this.timeAr,
    required this.timeEn,
    required this.isVisit,
    this.isBlocked = false,
    required this.titleAr,
    required this.titleEn,
    this.metaAr = '',
    this.metaEn = '',
    this.initialsAr = '',
    this.initialsEn = '',
  });
}
