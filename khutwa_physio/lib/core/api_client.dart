import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' show MediaType;
import 'package:shared_preferences/shared_preferences.dart';

/// Backend base URL.
///
/// The default is the deployed API, so a build with no `--dart-define` still
/// works rather than silently pointing at a dev machine that isn't there.
/// On web the page origin is used, since the app is served alongside the API.
///
/// For local development pass the override explicitly:
///   Android emulator: --dart-define=API_URL=http://10.0.2.2:3000
///   real device:      --dart-define=API_URL=http://192.168.x.x:3000
const String _apiUrlOverride = String.fromEnvironment('API_URL');
const String _productionApiUrl = 'https://khutwa-production.up.railway.app';
final String apiBase = _apiUrlOverride.isNotEmpty
    ? _apiUrlOverride
    : (kIsWeb ? Uri.base.origin : _productionApiUrl);

/// A therapist's published photo, or null when they have none. [version]
/// is `photoUpdatedAt` from the API — part of the URL so a new approved
/// photo isn't hidden behind a cached old one.
String? therapistPhotoUrl(String? therapistId, Object? version) {
  if (therapistId == null || therapistId.isEmpty || version == null) return null;
  final v = DateTime.tryParse(version.toString())?.millisecondsSinceEpoch ?? version.hashCode;
  return '$apiBase/api/therapists/$therapistId/photo?v=$v';
}

/// Requests are given a generous timeout so a slow dev server doesn't hang
/// the UI forever, but still fail eventually instead of spinning silently.
const _requestTimeout = Duration(seconds: 30);

class ApiException implements Exception {
  final String message;
  final int statusCode;
  final Map<String, dynamic>? body;
  ApiException(this.message, this.statusCode, [this.body]);
  @override
  String toString() => message;

  /// The server rejected the identity itself: invalid token (401) or no
  /// permission (403). Only these justify dropping the session.
  bool get isAuthFailure => statusCode == 401 || statusCode == 403;
}

bool isAuthFailure(Object e) => e is ApiException && e.isAuthFailure;

/// A human-readable message for a caught exception, suitable for a SnackBar.
String describeError(Object e) {
  if (e is ApiException) return e.message;
  final text = e.toString();
  final isNetwork = e is http.ClientException ||
      e is TimeoutException ||
      text.contains('SocketException') ||
      text.contains('Connection closed') ||
      text.contains('Connection reset') ||
      text.contains('Failed host lookup');
  if (isNetwork) return 'Network error — check your connection and try again.';
  return 'Something went wrong: $text';
}

/// Talks to the Khutwa NestJS backend at `$apiBase/api`.
///
/// Holds a short-lived access token plus a rotating refresh token in memory,
/// persisted to SharedPreferences so a session survives an app restart.
/// On a 401 it transparently refreshes the access token once and retries the
/// original request before giving up.
class ApiClient {
  String? _accessToken;
  String? _refreshToken;

  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;
  bool get isLoggedIn => _accessToken != null;

  /// Called after a session is dropped because the refresh token itself was
  /// rejected by the server (not just a transient failure).
  void Function()? onSessionEnded;

  Future<void> loadTokens() async {
    final prefs = await SharedPreferences.getInstance();
    _accessToken = prefs.getString('accessToken');
    _refreshToken = prefs.getString('refreshToken');
  }

  Future<void> saveTokens(String access, String refresh) async {
    _accessToken = access;
    _refreshToken = refresh;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('accessToken', access);
    await prefs.setString('refreshToken', refresh);
  }

  /// Clears local tokens (and best-effort tells the server to revoke the
  /// refresh token). Never throws — logout should always succeed locally
  /// even if the network call fails.
  Future<void> clearTokens() async {
    if (_refreshToken != null) {
      try {
        await http.post(
          Uri.parse('$apiBase/api/auth/logout'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'refreshToken': _refreshToken}),
        );
      } catch (_) {
        // Best-effort — local state is cleared regardless.
      }
    }
    _accessToken = null;
    _refreshToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('accessToken');
    await prefs.remove('refreshToken');
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_accessToken != null) 'Authorization': 'Bearer $_accessToken',
      };

  dynamic _decode(http.Response res) {
    final body = res.body.isEmpty ? {} : jsonDecode(res.body);
    if (res.statusCode >= 400) {
      final message = body is Map ? body['message'] : null;
      final text = message is List ? message.join(', ') : message?.toString();
      throw ApiException(
        text ?? 'Unexpected error',
        res.statusCode,
        body is Map<String, dynamic> ? body : null,
      );
    }
    return body;
  }

  Future<bool>? _refreshing;

  /// Rotates the token pair. Concurrent callers (several requests hitting a
  /// 401 at once, or the realtime socket) share one refresh: the refresh
  /// token is single-use, so a second parallel call would be rejected and
  /// end the session.
  Future<bool> _tryRefresh() {
    return _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);
  }

  /// Gets a fresh access token; false when offline or the session is over.
  Future<bool> refreshSession() async {
    try {
      return await _tryRefresh();
    } catch (_) {
      return false;
    }
  }

  Future<bool> _doRefresh() async {
    final refresh = _refreshToken;
    if (refresh == null) return false;
    final res = await http
        .post(
          Uri.parse('$apiBase/api/auth/refresh'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'refreshToken': refresh}),
        )
        .timeout(_requestTimeout);
    if (res.statusCode == 401 || res.statusCode == 403) {
      await clearTokens();
      onSessionEnded?.call();
      return false;
    }
    if (res.statusCode >= 400) return false;
    final body = jsonDecode(res.body);
    await saveTokens(body['accessToken'], body['refreshToken']);
    return true;
  }

  Future<dynamic> _send(
    Future<http.Response> Function() request, {
    bool retried = false,
  }) async {
    final res = await request().timeout(_requestTimeout);
    if (res.statusCode == 401 && !retried && _refreshToken != null) {
      if (await _tryRefresh()) return _send(request, retried: true);
    }
    return _decode(res);
  }

  Future<dynamic> get(String path) =>
      _send(() => http.get(Uri.parse('$apiBase/api$path'), headers: _headers));

  Future<dynamic> post(String path, [Map<String, dynamic>? body]) => _send(
        () => http.post(
          Uri.parse('$apiBase/api$path'),
          headers: _headers,
          body: jsonEncode(body ?? {}),
        ),
      );

  Future<dynamic> put(String path, [Map<String, dynamic>? body]) => _send(
        () => http.put(
          Uri.parse('$apiBase/api$path'),
          headers: _headers,
          body: jsonEncode(body ?? {}),
        ),
      );

  Future<dynamic> patch(String path, [Map<String, dynamic>? body]) => _send(
        () => http.patch(
          Uri.parse('$apiBase/api$path'),
          headers: _headers,
          body: jsonEncode(body ?? {}),
        ),
      );

  /// Uploads one file as multipart/form-data (field "file") with extra text
  /// [fields]. The request is rebuilt on a token-refresh retry.
  Future<dynamic> postFile(
    String path, {
    required List<int> bytes,
    required String filename,
    required String mimeType,
    Map<String, String> fields = const {},
  }) =>
      _send(() async {
        final req = http.MultipartRequest('POST', Uri.parse('$apiBase/api$path'))
          ..fields.addAll(fields)
          ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: filename, contentType: MediaType.parse(mimeType)));
        if (_accessToken != null) req.headers['Authorization'] = 'Bearer $_accessToken';
        return http.Response.fromStream(await req.send());
      });

  Future<dynamic> delete(String path) => _send(
        () => http.delete(Uri.parse('$apiBase/api$path'), headers: _headers),
      );
}
