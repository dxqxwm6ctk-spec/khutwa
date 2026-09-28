import 'dart:io';

import '../core/api_client.dart';

/// Wraps `/api/notifications/device-token` — registers or drops this
/// device's FCM token so the backend's push outbox knows where to deliver.
class PushRepository {
  PushRepository(this._api);

  final ApiClient _api;

  Future<void> registerDevice(String token) => _api.post('/notifications/device-token', {
        'token': token,
        'platform': Platform.isIOS ? 'IOS' : 'ANDROID',
      });

  Future<void> unregisterDevice(String token) => _api.delete('/notifications/device-token?token=${Uri.encodeComponent(token)}');
}
