import '../core/api_client.dart';
import '../models/earning_record.dart';

/// Wraps `/api/earnings/*` (therapist-only). Patients pay therapists in
/// cash; these report what was collected and the commission owed to Khutwa.
class EarningsRepository {
  EarningsRepository(this._api);

  final ApiClient _api;

  /// `{ sessionsThisMonth, collectedThisMonth, commissionThisMonth,
  ///    netThisMonth, averageNetPerSession, owedToPlatform, owedCount,
  ///    weekly: int[6] (net, oldest first) }`.
  ///
  /// [month] is `YYYY-MM` (Amman time); the "ThisMonth" fields then refer to
  /// that month, while the owed balance and weekly chart stay current.
  Future<Map<String, dynamic>> summary({String? month}) async {
    return await _api.get('/earnings/summary${month == null ? '' : '?month=$month'}') as Map<String, dynamic>;
  }

  /// The latest 50 sessions, or every session of [month].
  Future<List<EarningRecord>> list({String? month}) async {
    final json = await _api.get('/earnings${month == null ? '' : '?month=$month'}') as List<dynamic>;
    return json.map((e) => EarningRecord.fromJson(e as Map<String, dynamic>)).toList();
  }
}
