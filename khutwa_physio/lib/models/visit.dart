import '../core/format.dart';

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

  /// Local-time start of the visit; null for the placeholder visit.
  final DateTime? scheduledAt;

  final String patientPhone;

  /// The booking account's user id — the chat thread key.
  final String patientId;
  final List<VisitFile> files;

  /// Travel allowance the patient pays on top of [fee] for home visits.
  final int transportFee;

  /// Unpaid late-cancellation fees from the patient's earlier bookings,
  /// collected with this visit and passed on to Khutwa in full.
  final int carriedLateFees;

  /// What the therapist collects in cash at the end of the visit.
  int get amountToCollect => fee + transportFee + carriedLateFees;

  /// Visit address coordinates, when the patient placed a pin.
  final double? addressLat;
  final double? addressLng;

  /// Progress already saved on the server for an in-progress session, so a
  /// reopened session (e.g. after an app restart) resumes where it left off.
  final Set<String> doneExerciseIds;
  final int? painScore;
  final String sessionNote;
  final int elapsedSeconds;

  /// True once the therapist has marked arrival (or gone further), so the
  /// visit screen offers "start session" rather than "I've arrived".
  /// An online session rather than a home visit.
  final bool online;

  /// Khutwa's commission on this visit, fixed at booking (null for older
  /// bookings).
  final int? commissionPct;

  /// When the session timer started.
  final DateTime? startedAt;

  bool get hasArrived => rawStatus == 'ARRIVED' || rawStatus == 'IN_SESSION';
  bool get isEnRoute => rawStatus == 'EN_ROUTE';
  bool get inSession => rawStatus == 'IN_SESSION';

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
    this.scheduledAt,
    this.patientPhone = '',
    this.patientId = '',
    this.files = const [],
    this.doneExerciseIds = const {},
    this.painScore,
    this.sessionNote = '',
    this.elapsedSeconds = 0,
    this.online = false,
    this.commissionPct,
    this.startedAt,
    this.addressLat,
    this.addressLng,
    this.transportFee = 0,
    this.carriedLateFees = 0,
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
    final initials = (patient?['avatarInitials'] as String?)?.trim().isNotEmpty == true
        ? (patient!['avatarInitials'] as String).trim()
        : initialsOf(name);
    final scheduledAt = DateTime.tryParse(json['scheduledAt'] as String? ?? '')?.toLocal();
    final time = scheduledAt == null ? '' : hhmm(scheduledAt);
    final durationMinutes = (json['durationMinutes'] as num?)?.toInt() ?? 60;
    final rawStatus = json['status'] as String? ?? '';
    final address = json['address'] as Map<String, dynamic>?;
    final online = json['mode'] == 'ONLINE';
    final files = (json['files'] as List<dynamic>? ?? const [])
        .map((f) => VisitFile.fromJson(f as Map<String, dynamic>))
        .toList();
    return Visit(
      key: key,
      initialsAr: initials,
      initialsEn: initials,
      nameAr: name,
      nameEn: name,
      conditionAr: json['conditionAr'] as String? ?? '',
      conditionEn: json['conditionEn'] as String? ?? '',
      areaAr: online ? 'جلسة أونلاين' : (address?['titleAr'] as String? ?? ''),
      areaEn: online ? 'Online session' : (address?['titleEn'] as String? ?? ''),
      addressAr: address?['detailAr'] as String? ?? '',
      addressEn: address?['detailEn'] as String? ?? '',
      noteAr: json['patientNoteAr'] as String? ?? '',
      noteEn: json['patientNoteEn'] as String? ?? '',
      timeAr: time,
      timeEn: time,
      durAr: '$durationMinutes د',
      durEn: '$durationMinutes min',
      status: _statusFrom(rawStatus),
      fee: (json['fee'] as num?)?.toInt() ?? 0,
      // paymentCollection is only set at wrap-up; before that, the booking's
      // chosen method is the best signal of how the patient will pay.
      paidCash: json['paymentCollection'] != null
          ? json['paymentCollection'] != 'APP'
          : (json['paymentMethod'] as String? ?? 'CASH') == 'CASH',
      durationMinutes: durationMinutes,
      appointmentId: json['id'] as String? ?? '',
      rawStatus: rawStatus,
      scheduledAt: scheduledAt,
      patientPhone: patient?['phone'] as String? ?? '',
      patientId: patient?['id'] as String? ?? '',
      files: files,
      doneExerciseIds: {
        for (final c in json['exerciseChecks'] as List<dynamic>? ?? const [])
          if ((c as Map<String, dynamic>)['done'] == true) c['exerciseId'] as String,
      },
      painScore: (json['painScore'] as num?)?.toInt(),
      sessionNote: json['sessionNoteEn'] as String? ?? json['sessionNoteAr'] as String? ?? '',
      elapsedSeconds: (json['elapsedSeconds'] as num?)?.toInt() ?? 0,
      online: online,
      commissionPct: (json['commissionPct'] as num?)?.toInt(),
      startedAt: DateTime.tryParse(json['startedAt'] as String? ?? '')?.toLocal(),
      transportFee: (json['transportFee'] as num?)?.toInt() ?? 0,
      carriedLateFees: (json['carriedLateFees'] as num?)?.toInt() ?? 0,
      addressLat: (address?['lat'] as num?)?.toDouble(),
      addressLng: (address?['lng'] as num?)?.toDouble(),
    );
  }

  static String hhmm(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  static VisitStatus _statusFrom(String backendStatus) => switch (backendStatus) {
        'EN_ROUTE' || 'ARRIVED' || 'IN_SESSION' => VisitStatus.enRoute,
        'DONE' => VisitStatus.done,
        'CONFIRMED' => VisitStatus.confirmed,
        _ => VisitStatus.next, // PENDING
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
    this.url = '',
    this.id = '',
    this.uploadedById = '',
  });

  /// Only set for files not stored by the API (legacy); uploads open through
  /// a signed link from AppState.openFileLink.
  final String url;
  final String id;
  final String uploadedById;

  /// From an `AppointmentFile`: `{ id, titleAr, titleEn, kind, url, createdAt }`.
  factory VisitFile.fromJson(Map<String, dynamic> json) {
    final kind = (json['kind'] as String? ?? '').toUpperCase();
    final isImage = kind == 'IMAGE' || kind == 'PHOTO' || kind == 'XRAY' || (json['mimeType'] as String? ?? '').startsWith('image/');
    final createdAt = DateTime.tryParse(json['createdAt'] as String? ?? '')?.toLocal();
    final meta = createdAt == null ? '' : '${createdAt.day}/${createdAt.month}/${createdAt.year}';
    return VisitFile(
      kindAr: isImage ? 'صورة' : 'ملف',
      kindEn: isImage ? 'IMG' : 'DOC',
      titleAr: json['titleAr'] as String? ?? '',
      titleEn: json['titleEn'] as String? ?? '',
      metaAr: meta,
      metaEn: meta,
      isImage: isImage,
      url: json['url'] as String? ?? '',
      id: json['id'] as String? ?? '',
      uploadedById: json['uploadedById'] as String? ?? '',
    );
  }
}
