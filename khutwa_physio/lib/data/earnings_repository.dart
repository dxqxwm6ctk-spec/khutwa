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
  Future<Map<String, dynamic>> summary() async {
    return await _api.get('/earnings/summary') as Map<String, dynamic>;
  }

  Future<List<EarningRecord>> list() async {
    final json = await _api.get('/earnings') as List<dynamic>;
    return json.map((e) => EarningRecord.fromJson(e as Map<String, dynamic>)).toList();
  }
}
