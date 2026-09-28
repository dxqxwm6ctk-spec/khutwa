import '../core/api_client.dart';
import '../models/support_thread.dart';

/// Wraps `/api/support/*` — the user's single conversation with the admin
/// team (not with a specific admin).
class SupportRepository {
  SupportRepository(this._api);

  final ApiClient _api;

  /// The caller's current or most recent thread, or null if they've never
  /// started one.
  Future<SupportThread?> myThread() async {
    final json = await _api.get('/support/thread');
    if (json == null) return null;
    return SupportThread.fromJson(json as Map<String, dynamic>);
  }

  Future<SupportThread> startThread() async {
    final json = await _api.post('/support/thread') as Map<String, dynamic>;
    return SupportThread.fromJson(json);
  }

  Future<SupportMessage> sendMessage(String threadId, String text) async {
    final json = await _api.post('/support/thread/$threadId/messages', {'text': text}) as Map<String, dynamic>;
    return SupportMessage.fromJson(json);
  }
}
