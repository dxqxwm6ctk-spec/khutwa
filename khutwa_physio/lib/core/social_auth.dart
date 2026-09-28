import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Google and Apple sign-in through Firebase Auth. The Firebase session is
/// only used to obtain an ID token for the backend's `/auth/social`, which
/// then issues the app's own session tokens like the phone OTP flow does.
class SocialAuth {
  static bool _googleInitialized = false;

  /// Sign in with Apple is offered on iPhone (App Store rules require it
  /// next to any other third-party sign-in there).
  static bool get appleAvailable => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  static Future<void> _ensureFirebase() async {
    if (Firebase.apps.isEmpty) await Firebase.initializeApp();
  }

  /// Shows the Google account picker. Returns a Firebase ID token, or null
  /// when the user dismisses it.
  static Future<String?> signInWithGoogle() async {
    await _ensureFirebase();
    final google = GoogleSignIn.instance;
    if (!_googleInitialized) {
      await google.initialize();
      _googleInitialized = true;
    }
    final GoogleSignInAccount account;
    try {
      account = await google.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
    final credential = GoogleAuthProvider.credential(idToken: account.authentication.idToken);
    final result = await FirebaseAuth.instance.signInWithCredential(credential);
    return result.user?.getIdToken();
  }

  /// Shows the native Sign in with Apple sheet. Returns a Firebase ID token,
  /// or null when the user cancels.
  static Future<String?> signInWithApple() async {
    await _ensureFirebase();
    final provider = AppleAuthProvider()
      ..addScope('email')
      ..addScope('name');
    try {
      final result = await FirebaseAuth.instance.signInWithProvider(provider);
      return result.user?.getIdToken();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'canceled' || e.code == 'web-context-canceled') return null;
      rethrow;
    }
  }

  /// Apple requires apps to revoke the user's Sign in with Apple tokens when
  /// they delete their account. Re-prompts Apple for a fresh authorization
  /// code (revocation needs one) — only when this device's Firebase session
  /// came from Apple. Best-effort: the account deletion itself doesn't
  /// depend on it.
  static Future<void> revokeAppleIfSignedIn() async {
    if (!appleAvailable || Firebase.apps.isEmpty) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || !user.providerData.any((p) => p.providerId == 'apple.com')) return;
    try {
      final result = await user.reauthenticateWithProvider(AppleAuthProvider());
      final code = result.additionalUserInfo?.authorizationCode;
      if (code != null) await FirebaseAuth.instance.revokeTokenWithAuthorizationCode(code);
    } catch (_) {}
  }

  /// Clears the cached provider session so the next sign-in shows the
  /// picker again (e.g. after logging out to switch accounts).
  static Future<void> signOut() async {
    if (Firebase.apps.isEmpty) return;
    try {
      await FirebaseAuth.instance.signOut();
      if (_googleInitialized) await GoogleSignIn.instance.signOut();
    } catch (_) {}
  }
}
