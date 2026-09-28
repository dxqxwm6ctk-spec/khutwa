import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

import 'api_client.dart';

/// Live push from the API (socket.io, namespace `/realtime`).
///
/// Authenticates with the current access token on every (re)connect. When
/// the server rejects it (expired token) the session is refreshed once and
/// the socket reconnects. Everything here is best-effort: screens still load
/// their data over HTTP, so a missing socket only means "not instant".
class RealtimeClient {
  RealtimeClient(this._api);

  final ApiClient _api;
  io.Socket? _socket;
  DateTime? _lastRefresh;

  /// Called for every `chat:message` event (the saved message plus the
  /// thread's patientId/therapistId).
  void Function(Map<String, dynamic> message)? onChatMessage;

  /// Called for every `chat:read` event: the other party opened the thread
  /// (`{ threadId, readerId, readAt, patientId, therapistId }`).
  void Function(Map<String, dynamic> event)? onChatRead;

  /// Called for every `verification:update` event: an admin decided on the
  /// therapist's application (`{ stage }`).
  void Function(Map<String, dynamic> event)? onVerificationUpdate;

  /// Called for `support:message`, `support:accepted` and `support:closed` —
  /// the caller just reloads the thread rather than patching it in place.
  void Function()? onSupportUpdate;

  /// Called when the connection comes up or drops.
  void Function(bool connected)? onConnectionChanged;

  bool get connected => _socket?.connected ?? false;

  void connect() {
    if (_socket != null || !_api.isLoggedIn) return;
    final socket = io.io(
      '$apiBase/realtime',
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .enableForceNew()
          .enableReconnection()
          .setReconnectionDelayMax(15000)
          .setAuthFn((cb) => cb({'token': _api.accessToken ?? ''}))
          .build(),
    );
    socket.onConnect((_) => onConnectionChanged?.call(true));
    socket.onDisconnect((_) => onConnectionChanged?.call(false));
    socket.on('chat:message', (data) {
      if (data is Map) onChatMessage?.call(Map<String, dynamic>.from(data));
    });
    socket.on('chat:read', (data) {
      if (data is Map) onChatRead?.call(Map<String, dynamic>.from(data));
    });
    socket.on('verification:update', (data) {
      if (data is Map) onVerificationUpdate?.call(Map<String, dynamic>.from(data));
    });
    socket.on('support:message', (_) => onSupportUpdate?.call());
    socket.on('support:accepted', (_) => onSupportUpdate?.call());
    socket.on('support:closed', (_) => onSupportUpdate?.call());
    socket.on('auth_error', (_) => _reauthenticate());
    _socket = socket..connect();
  }

  /// The server drops a socket whose token has expired and doesn't retry by
  /// itself, so refresh (at most once a minute) and connect again.
  Future<void> _reauthenticate() async {
    final now = DateTime.now();
    if (_lastRefresh != null && now.difference(_lastRefresh!) < const Duration(minutes: 1)) return;
    _lastRefresh = now;
    if (await _api.refreshSession()) {
      _socket?.connect();
    } else {
      debugPrint('realtime: could not refresh the session');
    }
  }

  void disconnect() {
    _socket?.dispose();
    _socket = null;
    onConnectionChanged?.call(false);
  }
}
