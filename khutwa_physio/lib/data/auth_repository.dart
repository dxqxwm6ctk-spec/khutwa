import '../core/api_client.dart';

/// Wraps `/api/auth/*`.
class AuthRepository {
  AuthRepository(this._api);

  final ApiClient _api;

  /// `{ phone, message, devCode? }` — `devCode` is only present outside
  /// production when no real SMS provider is configured (true for local dev).
  Future<Map<String, dynamic>> requestOtp(String phone) async {
    return await _api.post('/auth/otp/request', {'phone': phone}) as Map<String, dynamic>;
  }

  /// `{ accessToken, refreshToken, user: { id, phone, name, role, ... } }`.
  /// [role] is only honored by the backend on first-time signup (an existing
  /// user keeps their stored role); pass it so a brand-new phone number
  /// registers as the role chosen on the role-selection screen.
  Future<Map<String, dynamic>> verifyOtp(String phone, String code, {String? name, String? role}) async {
    final body = {
      'phone': phone,
      'code': code,
      'name': ?name,
      'role': ?role,
    };
    return await _api.post('/auth/otp/verify', body) as Map<String, dynamic>;
  }

  /// Google or Apple. Same response shape as [verifyOtp]; [idToken] is a
  /// Firebase ID token.
  Future<Map<String, dynamic>> socialSignIn(String idToken, {String? role}) async {
    return await _api.post('/auth/social', {'idToken': idToken, 'role': ?role}) as Map<String, dynamic>;
  }

  /// Sends an OTP to attach [phone] to the signed-in account.
  Future<Map<String, dynamic>> requestPhoneLink(String phone) async {
    return await _api.post('/auth/phone/request', {'phone': phone}) as Map<String, dynamic>;
  }

  /// Returns the updated user once the number is verified.
  Future<Map<String, dynamic>> verifyPhoneLink(String phone, String code) async {
    return await _api.post('/auth/phone/verify', {'phone': phone, 'code': code}) as Map<String, dynamic>;
  }

  Future<void> deleteAccount() async {
    await _api.delete('/auth/me');
  }

  Future<Map<String, dynamic>> updateMe({required String name}) async {
    return await _api.patch('/auth/me', {'name': name}) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> me() async {
    return await _api.get('/auth/me') as Map<String, dynamic>;
  }
}

/// Standalone free function so [AppState] can log out even when it only
/// holds an [ApiClient] reference — kept here rather than as a repository
/// method since logout is really an [ApiClient] concern (it also clears
/// local tokens), this just triggers the server-side revoke via the client.
Future<void> logout(ApiClient api) => api.clearTokens();
