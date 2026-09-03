import '../core/api_client.dart';

/// Wraps `/api/appointments/*`. Returns raw decoded JSON (Map/List) rather
/// than app models — callers on both patient and provider sides build very
/// different view models (Booking vs Visit/VisitRequest) from the same
/// Appointment shape, so mapping happens at the call site.
class AppointmentsRepository {
  AppointmentsRepository(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> create({
    required String therapistId,
    String? familyMemberId,
    String? addressId,
    String mode = 'HOME',
    required DateTime scheduledAt,
    int? durationMinutes,
    required String conditionAr,
    required String conditionEn,
    String? patientNoteAr,
    String? patientNoteEn,
    String? paymentMethod,
  }) async {
    final body = <String, dynamic>{
      'therapistId': therapistId,
      'familyMemberId': ?familyMemberId,
      'addressId': ?addressId,
      'mode': mode,
      'scheduledAt': scheduledAt.toUtc().toIso8601String(),
      'durationMinutes': ?durationMinutes,
      'conditionAr': conditionAr,
      'conditionEn': conditionEn,
      'patientNoteAr': ?patientNoteAr,
      'patientNoteEn': ?patientNoteEn,
      'paymentMethod': ?paymentMethod,
    };
    return await _api.post('/appointments', body) as Map<String, dynamic>;
  }

  Future<List<dynamic>> mine({required bool past}) async {
    final tab = past ? 'past' : 'upcoming';
    return await _api.get('/appointments/mine?tab=$tab') as List<dynamic>;
  }

  Future<List<dynamic>> therapistToday() async {
    return await _api.get('/appointments/therapist/today') as List<dynamic>;
  }

  Future<List<dynamic>> therapistAgenda(String date) async {
    return await _api.get('/appointments/therapist/agenda?date=$date') as List<dynamic>;
  }

  Future<Map<String, dynamic>> one(String id) async {
    return await _api.get('/appointments/$id') as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> accept(String id) async {
    return await _api.patch('/appointments/$id/accept') as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> decline(String id) async {
    return await _api.patch('/appointments/$id/decline') as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> markArrived(String id) async {
    return await _api.patch('/appointments/$id/arrived') as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> startSession(String id) async {
    return await _api.patch('/appointments/$id/start-session') as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateSession(
    String id, {
    List<Map<String, dynamic>>? exerciseChecks,
    int? painScore,
    String? sessionNoteAr,
    String? sessionNoteEn,
    int? elapsedSeconds,
  }) async {
    final body = <String, dynamic>{
      'exerciseChecks': ?exerciseChecks,
      'painScore': ?painScore,
      'sessionNoteAr': ?sessionNoteAr,
      'sessionNoteEn': ?sessionNoteEn,
      'elapsedSeconds': ?elapsedSeconds,
    };
    return await _api.patch('/appointments/$id/session', body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> wrapUp(
    String id, {
    required List<String> homePlanSelected,
    required String paymentCollection, // 'CASH' | 'APP'
  }) async {
    final body = {
      'homePlanSelected': homePlanSelected,
      'paymentCollection': paymentCollection,
    };
    return await _api.patch('/appointments/$id/wrap-up', body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> review(
    String id, {
    required int stars,
    required String textAr,
    required String textEn,
  }) async {
    final body = {'stars': stars, 'textAr': textAr, 'textEn': textEn};
    return await _api.post('/appointments/$id/review', body) as Map<String, dynamic>;
  }
}
