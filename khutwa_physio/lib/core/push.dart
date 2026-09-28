import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Handles the messages Firebase delivers while the app is in the
/// background or fully closed. Must be a top-level (or static) function —
/// the platform runs it in its own isolate, separate from the running app.
@pragma('vm:entry-point')
Future<void> firebasePushBackgroundHandler(RemoteMessage message) async {
  // Nothing to do here yet: the OS already shows the system notification
  // from the payload's `notification` block. This exists so a later need
  // (e.g. updating a local unread-count cache) has somewhere to go without
  // wiring a new isolate entry point.
}

/// Thin wrapper around firebase_messaging. Every call is best-effort and
/// never throws into the caller — a push failure must not block sign-in,
/// sign-out or app startup, the same way a failed WhatsApp OTP send falls
/// back to SMS instead of blowing up the request.
class PushClient {
  bool _initialized = false;
  String? _token;

  /// Called for every FCM token this device is issued: on first init, and
  /// again whenever Firebase silently rotates it. The caller (AppState)
  /// forwards it to the backend while signed in.
  void Function(String token)? onToken;

  /// Called when a push notification is tapped and the app is opened from
  /// it (cold start or from the background) — [data] is the payload's data
  /// block (e.g. `{ notificationId, kind }`).
  void Function(Map<String, dynamic> data)? onNotificationTapped;

  /// Sets up Firebase, requests permission and starts listening. Safe to
  /// call once at startup regardless of login state — registering the token
  /// with the backend only happens once the caller is signed in.
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      await Firebase.initializeApp();
    } catch (e) {
      // No FIREBASE_OPTIONS / config files shipped yet (google-services.json,
      // GoogleService-Info.plist) — push is simply unavailable until they
      // are. The in-app notification list still works over plain HTTP.
      debugPrint('push: Firebase not configured, push disabled: $e');
      _initialized = false;
      return;
    }
    FirebaseMessaging.onBackgroundMessage(firebasePushBackgroundHandler);
    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission(alert: true, badge: true, sound: true);
    // iOS: foreground notifications are silent by default; show them like
    // any other push instead of only updating the badge.
    await messaging.setForegroundNotificationPresentationOptions(alert: true, badge: true, sound: true);

    _token = await messaging.getToken();
    if (_token != null) onToken?.call(_token!);
    messaging.onTokenRefresh.listen((t) {
      _token = t;
      onToken?.call(t);
    });

    FirebaseMessaging.onMessage.listen((message) {
      // Foreground messages don't auto-show a system banner on Android; the
      // in-app toast/notification bell badge (via AppState.loadNotifications
      // on the next poll) is the foreground signal instead.
    });
    FirebaseMessaging.onMessageOpenedApp.listen((message) => onNotificationTapped?.call(message.data));
    final openedFrom = await messaging.getInitialMessage();
    if (openedFrom != null) onNotificationTapped?.call(openedFrom.data);
  }

  String? get token => _token;

  Future<void> deleteToken() async {
    if (!_initialized) return;
    try {
      await FirebaseMessaging.instance.deleteToken();
    } catch (e) {
      debugPrint('push: could not delete token: $e');
    }
  }
}
