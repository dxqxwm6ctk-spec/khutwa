import '../core/format.dart';
import 'bi.dart';
import 'visit_stage.dart';

enum BookingTab { upcoming, past }

enum BookingStatus { confirmed, pending, done, cancelled }

/// A booking as shown in the "My bookings" list. Actions (primary/secondary)
/// are resolved by the screen based on [status], mirroring the source app's
/// per-item action mapping.
class Booking {
  const Booking({
    required this.id,
    required this.tab,
    required this.providerId,
    required this.detail,
    required this.status,
    this.providerName = const Bi('', ''),
    this.providerInitials = const Bi('', ''),
    this.scheduledAt,
    this.durationMinutes = 60,
    this.stage = VisitStage.confirmed,
    this.isHome = true,
  });

  /// The full status (on the way, arrived, …), for status chips. [status]
  /// groups these for the bookings list's actions.
  final VisitStage stage;

  /// A home visit, as opposed to an online session.
  final bool isHome;

  final DateTime? scheduledAt;
  final int durationMinutes;

  final String id;
  final BookingTab tab;
  final String providerId;
  final Bi detail;
  final BookingStatus status;

  /// Carried directly from the appointment's embedded `therapist` so the
  /// bookings list doesn't need a separate lookup by id.
  final Bi providerName;
  final Bi providerInitials;

  /// From `GET /api/appointments/mine?tab=upcoming|past`:
  /// `{ id, status, scheduledAt, mode, therapist: { userId, user: { name } } }`.
  /// [tab] is passed in separately since the backend splits by query param
  /// rather than returning it per-item.
  factory Booking.fromJson(Map<String, dynamic> json, BookingTab tab) {
    final therapist = json['therapist'] as Map<String, dynamic>?;
    final therapistUser = therapist?['user'] as Map<String, dynamic>?;
    final name = (therapistUser?['name'] as String?)?.trim() ?? '';
    final initials = initialsOf(name);
    final scheduledAt = DateTime.tryParse(json['scheduledAt'] as String? ?? '')?.toLocal();
    final detailText = scheduledAt == null
        ? ''
        : '${scheduledAt.day}/${scheduledAt.month} ${scheduledAt.hour.toString().padLeft(2, '0')}:${scheduledAt.minute.toString().padLeft(2, '0')}';
    return Booking(
      id: json['id'] as String? ?? '',
      tab: tab,
      providerId: therapist?['userId'] as String? ?? '',
      detail: Bi(detailText, detailText),
      status: _statusFrom(json['status'] as String? ?? ''),
      providerName: Bi(name, name),
      providerInitials: Bi(initials, initials),
      scheduledAt: scheduledAt,
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 60,
      stage: visitStageFromBackend(json['status'] as String? ?? ''),
      isHome: json['mode'] != 'ONLINE',
    );
  }

  static BookingStatus _statusFrom(String backendStatus) => switch (backendStatus) {
        'PENDING' => BookingStatus.pending,
        'DONE' => BookingStatus.done,
        'CANCELLED' || 'DECLINED' => BookingStatus.cancelled,
        _ => BookingStatus.confirmed, // CONFIRMED, EN_ROUTE, ARRIVED, IN_SESSION
      };
}
