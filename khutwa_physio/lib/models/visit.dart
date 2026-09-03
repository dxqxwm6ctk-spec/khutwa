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

  /// Real backend appointment id (cuid) — used for accept/decline/arrived/
  /// session/wrap-up API calls. Empty for pre-backend mock rows.
  final String appointmentId;

  /// Raw backend status string (e.g. "PENDING", "CONFIRMED", "ARRIVED",
  /// "IN_SESSION", "DONE") — kept alongside the coarser [VisitStatus] enum
  /// since screens need to distinguish "arrived" from "in session" for the
  /// action-button state, which [VisitStatus] doesn't represent.
  final String rawStatus;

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
    this.appointmentId = '',
    this.rawStatus = '',
  });

  /// Builds a [Visit] from an Appointment JSON object (as returned by
  /// `GET /api/appointments/therapist/today`, `/therapist/agenda`, or any of
  /// the single-appointment endpoints):
  /// `{ id, status, scheduledAt, durationMinutes, fee, paymentCollection,
  ///    conditionAr, conditionEn, patientNoteAr, patientNoteEn,
  ///    patient: { name }, ... }`.
  /// [key] is a caller-supplied local index (screens use it as a widget key
  /// / list index, not an identity — [appointmentId] is the real identity).
  factory Visit.fromJson(Map<String, dynamic> json, {required int key}) {
    final patient = json['patient'] as Map<String, dynamic>?;
    final name = (patient?['name'] as String?)?.trim() ?? '';
    final initials = name.isEmpty ? '?' : name.substring(0, 1);
    final scheduledAt = DateTime.tryParse(json['scheduledAt'] as String? ?? '');
    final time = scheduledAt == null
        ? ''
        : '${scheduledAt.hour.toString().padLeft(2, '0')}:${scheduledAt.minute.toString().padLeft(2, '0')}';
    final durationMinutes = (json['durationMinutes'] as num?)?.toInt() ?? 60;
    final rawStatus = json['status'] as String? ?? '';
    return Visit(
      key: key,
      initialsAr: initials,
      initialsEn: initials,
      nameAr: name,
      nameEn: name,
      conditionAr: json['conditionAr'] as String? ?? '',
      conditionEn: json['conditionEn'] as String? ?? '',
      areaAr: '',
      areaEn: '',
      addressAr: json['patientNoteAr'] as String? ?? '',
      addressEn: json['patientNoteEn'] as String? ?? '',
      noteAr: json['patientNoteAr'] as String? ?? '',
      noteEn: json['patientNoteEn'] as String? ?? '',
      timeAr: time,
      timeEn: time,
      durAr: '$durationMinutes د',
      durEn: '$durationMinutes min',
      status: _statusFrom(rawStatus),
      fee: (json['fee'] as num?)?.toInt() ?? 0,
      paidCash: (json['paymentCollection'] as String?) != 'APP',
      durationMinutes: durationMinutes,
      appointmentId: json['id'] as String? ?? '',
      rawStatus: rawStatus,
    );
  }

  static VisitStatus _statusFrom(String backendStatus) => switch (backendStatus) {
        'EN_ROUTE' => VisitStatus.enRoute,
        'DONE' => VisitStatus.done,
        'CONFIRMED' => VisitStatus.confirmed,
        _ => VisitStatus.next, // PENDING, ARRIVED, IN_SESSION
      };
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
