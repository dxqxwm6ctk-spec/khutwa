/// One row of the schedule agenda: a booked visit, an open slot, or blocked
/// time (provider side).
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

class WeekDay {
  final String dowAr;
  final String dowEn;
  final int num;
  final bool hasVisit;

  const WeekDay({
    required this.dowAr,
    required this.dowEn,
    required this.num,
    required this.hasVisit,
  });
}
