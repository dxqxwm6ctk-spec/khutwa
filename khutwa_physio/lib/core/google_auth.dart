import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Google sign-in through Firebase Auth. The Firebase session is only used to
/// obtain an ID token for the backend's `/auth/google`, which then issues the
/// app's own session tokens like the phone OTP flow does.
class GoogleAuth {
  static bool _initialized = false;

  /// Shows the account picker. Returns a Firebase ID token, or null when the
  /// user dismisses the picker.
  static Future<String?> signIn() async {
    if (Firebase.apps.isEmpty) await Firebase.initializeApp();
    final google = GoogleSignIn.instance;
    if (!_initialized) {
      await google.initialize();
      _initialized = true;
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

  /// Clears the cached Google account so the next sign-in shows the picker
  /// again (e.g. after logging out to switch accounts).
  static Future<void> signOut() async {
    if (Firebase.apps.isEmpty) return;
    try {
      await FirebaseAuth.instance.signOut();
      if (_initialized) await GoogleSignIn.instance.signOut();
    } catch (_) {}
  }
}
