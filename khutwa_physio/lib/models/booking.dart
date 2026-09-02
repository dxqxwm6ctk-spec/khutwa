import 'bi.dart';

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
  });

  final String id;
  final BookingTab tab;
  final int providerId;
  final Bi detail;
  final BookingStatus status;
}
