import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/errors/app_exception.dart';
import '../model/user_model.dart';

/// Talks to Firebase Authentication and stores the "Remember Me" choice.
class AuthRepository {
  AuthRepository({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  static const _kRememberMe = 'remember_me';
  static const _kEmail = 'remembered_email';

  final FirebaseAuth _auth;

  Future<UserModel> login({required String email, required String password}) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AppException('Login failed. Please try again.');
      }
      return UserModel(id: user.uid, email: user.email ?? email, name: user.displayName);
    } on FirebaseAuthException catch (e) {
      throw AppException(_loginMessage(e.code));
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw AppException(_resetMessage(e.code));
    }
  }

  Future<void> signOut() => _auth.signOut();

  /// True if a saved session exists AND the user chose "Remember Me".
  /// Firebase keeps users signed in by itself, so when "Remember Me" was
  /// unchecked we sign out here and the user logs in again.
  Future<bool> restoreSession() async {
    if (_auth.currentUser == null) return false;
    final saved = await loadRemembered();
    if (!saved.remember) {
      await _auth.signOut();
      return false;
    }
    return true;
  }

  /// Remember Me stores only the email, never the password.
  Future<({bool remember, String email})> loadRemembered() async {
    final prefs = await SharedPreferences.getInstance();
    final remember = prefs.getBool(_kRememberMe) ?? true;
    return (remember: remember, email: remember ? prefs.getString(_kEmail) ?? '' : '');
  }

  Future<void> saveRemembered({required bool remember, required String email}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kRememberMe, remember);
    if (remember) {
      await prefs.setString(_kEmail, email);
    } else {
      await prefs.remove(_kEmail);
    }
  }

  String _loginMessage(String code) => switch (code) {
        // Newer Firebase projects return invalid-credential for both a wrong
        // password and an unknown email, so one message covers all three.
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' =>
          'Incorrect email or password.',
        'invalid-email' => 'Enter a valid email address.',
        'user-disabled' => 'This account has been disabled. Please contact support.',
        'too-many-requests' => 'Too many attempts. Please wait a moment and try again.',
        'network-request-failed' =>
          'No internet connection. Please check your network and try again.',
        'operation-not-allowed' =>
          'Email login is not enabled for this project. Enable it in the Firebase console.',
        _ => 'Login failed. Please try again.',
      };

  String _resetMessage(String code) => switch (code) {
        'invalid-email' => 'Enter a valid email address.',
        'user-not-found' => 'No account was found with that email.',
        'too-many-requests' => 'Too many attempts. Please wait a moment and try again.',
        'network-request-failed' =>
          'No internet connection. Please check your network and try again.',
        _ => 'Could not send the reset email. Please try again.',
      };
}