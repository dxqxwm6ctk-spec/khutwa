import '../core/format.dart';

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

  /// Real backend appointment id (cuid) — used for the accept/decline call.
  /// Empty for pre-backend mock rows.
  final String appointmentId;

  /// When the request stops being answerable; drives the countdown.
  final DateTime? expiresAt;
  final DateTime? scheduledAt;
  final bool online;

  /// The patient's area (address title), when known.
  final String areaAr;
  final String areaEn;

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
    this.appointmentId = '',
    this.expiresAt,
    this.scheduledAt,
    this.online = false,
    this.areaAr = '',
    this.areaEn = '',
  });

  /// Builds a [VisitRequest] from a PENDING Appointment JSON object (as
  /// returned within `GET /api/appointments/therapist/today`):
  /// `{ id, status, scheduledAt, requestExpiresAt, fee, conditionAr,
  ///    conditionEn, patient: { name } }`.
  factory VisitRequest.fromJson(Map<String, dynamic> json, {required int key}) {
    final patient = json['patient'] as Map<String, dynamic>?;
    final name = (patient?['name'] as String?)?.trim() ?? '';
    final initials = initialsOf(name);
    final scheduledAt = DateTime.tryParse(json['scheduledAt'] as String? ?? '')?.toLocal();
    final hm = scheduledAt == null
        ? ''
        : '${scheduledAt.hour.toString().padLeft(2, '0')}:${scheduledAt.minute.toString().padLeft(2, '0')}';
    final when = scheduledAt == null ? '' : '${scheduledAt.day}/${scheduledAt.month} $hm';
    final expiresAt = DateTime.tryParse(json['requestExpiresAt'] as String? ?? '')?.toLocal();
    final mins = expiresAt?.difference(DateTime.now()).inMinutes;
    final address = json['address'] as Map<String, dynamic>?;
    final online = json['mode'] == 'ONLINE';
    return VisitRequest(
      key: key,
      initialsAr: initials,
      initialsEn: initials,
      nameAr: name,
      nameEn: name,
      conditionAr: json['conditionAr'] as String? ?? '',
      conditionEn: json['conditionEn'] as String? ?? '',
      whenAr: when,
      whenEn: when,
      whereAr: online ? 'أونلاين' : (address?['titleAr'] as String? ?? ''),
      whereEn: online ? 'Online' : (address?['titleEn'] as String? ?? ''),
      fee: (json['fee'] as num?)?.toInt() ?? 0,
      expiresAr: mins == null ? '' : (mins <= 0 ? 'منتهي' : 'ينتهي خلال $mins د'),
      expiresEn: mins == null ? '' : (mins <= 0 ? 'Expired' : 'Expires in $mins min'),
      appointmentId: json['id'] as String? ?? '',
      expiresAt: expiresAt,
      scheduledAt: scheduledAt,
      online: online,
      areaAr: address?['titleAr'] as String? ?? '',
      areaEn: address?['titleEn'] as String? ?? '',
    );
  }
}
