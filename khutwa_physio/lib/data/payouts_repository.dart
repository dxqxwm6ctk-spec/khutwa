import '../core/api_client.dart';
import '../models/payment_record.dart';

/// Wraps `/api/payouts/*` (therapist-only).
class PayoutsRepository {
  PayoutsRepository(this._api);

  final ApiClient _api;

  /// `{ totalThisMonth, sessionsThisMonth, averagePerSession, pendingAmount,
  ///    weekly: int[6] (oldest first) }`.
  Future<Map<String, dynamic>> summary() async {
    return await _api.get('/payouts/summary') as Map<String, dynamic>;
  }

  Future<List<PaymentRecord>> list() async {
    final json = await _api.get('/payouts') as List<dynamic>;
    return json.map((e) => PaymentRecord.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// `{ ok, settledAmount, settledCount }`.
  Future<Map<String, dynamic>> requestPayout() async {
    return await _api.post('/payouts/request') as Map<String, dynamic>;
  }
}
