import 'package:flutter_test/flutter_test.dart';

import 'package:khutwa_physio/state/app_state.dart';

void main() {
  late AppState app;
  final tomorrow = () {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 1);
  }();

  setUp(() => app = AppState());

  test('a free future slot is open', () {
    expect(app.isSlotOpen(tomorrow, '10:30'), isTrue);
  });

  test('past slots are closed', () {
    final yesterday = tomorrow.subtract(const Duration(days: 2));
    expect(app.isSlotOpen(yesterday, '10:30'), isFalse);
  });

  test('a slot overlapping a booked range is closed', () {
    app.selectedProviderBusy = [
      (DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 11), DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 12)),
    ];
    // 10:30 + 60 min home visit runs into the 11:00 booking.
    expect(app.isSlotOpen(tomorrow, '10:30'), isFalse);
    // A 30-minute online session at 10:30 ends exactly as it starts.
    app.setSessionType(SessionType.online);
    expect(app.isSlotOpen(tomorrow, '10:30'), isTrue);
    expect(app.isSlotOpen(tomorrow, '12:00'), isTrue);
  });

  test('home visits need an address before continuing', () {
    // Tomorrow, so the slot is still in the future whenever the test runs.
    app.setBookingDay(1);
    app.setBookingSlot('10:30');
    expect(app.bookingBlocker, isNotNull);
    app.setBookingAddress('addr-1');
    expect(app.bookingBlocker, isNull);
    app.setSessionType(SessionType.online);
    app.setBookingAddress('');
    expect(app.bookingBlocker, isNull);
  });

  test('transport fee only applies to home visits', () {
    app.configTransportFee = 4;
    expect(app.bookingTransportFee, 4);
    app.setSessionType(SessionType.online);
    expect(app.bookingTransportFee, 0);
  });
}
