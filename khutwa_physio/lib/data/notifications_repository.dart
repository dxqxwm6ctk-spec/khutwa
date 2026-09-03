import '../core/api_client.dart';
import '../models/notification.dart';

/// Wraps `/api/notifications` (shared by patient and therapist roles — the
/// backend scopes results to the caller's user id regardless of role).
class NotificationsRepository {
  NotificationsRepository(this._api);

  final ApiClient _api;

  Future<List<AppNotification>> list() async {
    final json = await _api.get('/notifications') as List<dynamic>;
    return json.map((e) => AppNotification.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> markRead(String id) => _api.patch('/notifications/$id/read');

  Future<void> markAllRead() => _api.patch('/notifications/read-all');
}
