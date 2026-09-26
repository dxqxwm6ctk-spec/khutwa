import 'package:flutter_test/flutter_test.dart';

import 'package:khutwa_physio/models/booking.dart';
import 'package:khutwa_physio/models/earning_record.dart';
import 'package:khutwa_physio/models/visit.dart';
import 'package:khutwa_physio/models/visit_request.dart';

void main() {
  group('Visit.fromJson', () {
    final json = {
      'id': 'appt-1',
      'status': 'IN_SESSION',
      'mode': 'HOME',
      'scheduledAt': '2026-09-26T14:30:00.000Z',
      'durationMinutes': 45,
      'fee': 25,
      'paymentMethod': 'CARD',
      'paymentCollection': null,
      'conditionAr': 'ألم ركبة',
      'conditionEn': 'Knee pain',
      'patientNoteEn': 'Ring twice',
      'elapsedSeconds': 600,
      'painScore': 6,
      'sessionNoteEn': 'Good progress',
      'patient': {'name': 'Sara Haddad', 'phone': '+962790000002', 'avatarInitials': 'SH'},
      'address': {'titleEn': 'Home', 'titleAr': 'البيت', 'detailEn': 'Khalda, St 5', 'detailAr': 'خلدا', 'lat': 31.99, 'lng': 35.86},
      'exerciseChecks': [
        {'exerciseId': 'ex-a', 'done': true},
        {'exerciseId': 'ex-b', 'done': false},
      ],
      'files': [
        {'titleEn': 'MRI', 'titleAr': 'رنين', 'kind': 'IMAGE', 'url': 'https://x/y.png', 'createdAt': '2026-09-01T00:00:00Z'},
      ],
    };

    test('shows the scheduled time in local time', () {
      final v = Visit.fromJson(json, key: 0);
      final local = DateTime.parse('2026-09-26T14:30:00.000Z').toLocal();
      expect(v.scheduledAt, local);
      expect(v.timeEn, '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}');
    });

    test('carries address, contact and session progress', () {
      final v = Visit.fromJson(json, key: 0);
      expect(v.areaEn, 'Home');
      expect(v.addressEn, 'Khalda, St 5');
      expect(v.addressLat, 31.99);
      expect(v.patientPhone, '+962790000002');
      expect(v.initialsEn, 'SH');
      expect(v.inSession, isTrue);
      expect(v.hasArrived, isTrue);
      expect(v.doneExerciseIds, {'ex-a'});
      expect(v.elapsedSeconds, 600);
      expect(v.painScore, 6);
      expect(v.files.single.isImage, isTrue);
    });

    test('infers the payment from the booking method until collected', () {
      expect(Visit.fromJson(json, key: 0).paidCash, isFalse);
      expect(Visit.fromJson({...json, 'paymentCollection': 'CASH'}, key: 0).paidCash, isTrue);
      expect(Visit.fromJson({...json, 'paymentMethod': 'CASH'}, key: 0).paidCash, isTrue);
    });

    test('online sessions are labelled instead of an address', () {
      final v = Visit.fromJson({...json, 'mode': 'ONLINE', 'address': null}, key: 0);
      expect(v.areaEn, 'Online session');
    });
  });

  group('VisitRequest.fromJson', () {
    test('labels time left to respond in both languages', () {
      final r = VisitRequest.fromJson({
        'id': 'r1',
        'scheduledAt': '2026-09-26T10:00:00Z',
        'requestExpiresAt': DateTime.now().add(const Duration(minutes: 9, seconds: 30)).toUtc().toIso8601String(),
        'fee': 30,
        'patient': {'name': 'Omar'},
      }, key: 0);
      expect(r.expiresEn, 'Expires in 9 min');
      expect(r.expiresAr, 'ينتهي خلال 9 د');
      expect(r.appointmentId, 'r1');
    });

    test('an expired request says so', () {
      final r = VisitRequest.fromJson({
        'id': 'r1',
        'requestExpiresAt': DateTime.now().subtract(const Duration(minutes: 1)).toUtc().toIso8601String(),
      }, key: 0);
      expect(r.expiresEn, 'Expired');
    });
  });

  test('Booking.fromJson maps statuses and keeps duration', () {
    Booking b(String status) => Booking.fromJson({
          'id': 'b1',
          'status': status,
          'scheduledAt': '2026-09-26T10:00:00Z',
          'durationMinutes': 30,
          'therapist': {'userId': 't1', 'user': {'name': 'Dr. Lina'}},
        }, BookingTab.upcoming);
    expect(b('PENDING').status, BookingStatus.pending);
    expect(b('EN_ROUTE').status, BookingStatus.confirmed);
    expect(b('DECLINED').status, BookingStatus.cancelled);
    expect(b('DONE').durationMinutes, 30);
    expect(b('DONE').providerId, 't1');
  });

  test('EarningRecord.fromJson: cash collected, commission owed', () {
    final e = EarningRecord.fromJson({
      'amount': 6,
      'pct': 22,
      'status': 'PENDING',
      'createdAt': '2026-09-26T10:00:00Z',
      'appointment': {'scheduledAt': '2026-09-25T10:00:00Z', 'fee': 25, 'transportFee': 3, 'patient': {'name': 'Sara'}},
    });
    expect(e.patientName, 'Sara');
    expect(e.collected, 28);
    expect(e.commission, 6);
    expect(e.net, 22);
    expect(e.settled, isFalse);
  });
}
