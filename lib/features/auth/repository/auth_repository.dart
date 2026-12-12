import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/errors/app_exception.dart';
import '../model/user_model.dart';

class AuthRepository {
  static const _kRememberMe = 'remember_me';
  static const _kEmail = 'remembered_email';

  Future<UserModel> login({required String email, required String password}) async {
    // TODO: replace with FirebaseAuth.instance.signInWithEmailAndPassword(...)
    // or a POST /login call to the Postman mock server.
    // Mock: any valid email with a password of 6+ characters succeeds.
    await Future.delayed(const Duration(milliseconds: 800));
    if (password.length < 6) {
      throw const AppException('Invalid email or password.');
    }
    return UserModel(id: 'merchant-1', email: email, name: 'Merchant');
  }

  Future<void> sendPasswordReset(String email) async {
    // TODO: replace with FirebaseAuth.instance.sendPasswordResetEmail(email: email)
    // or a POST /forgot-password call to the mock server.
    await Future.delayed(const Duration(milliseconds: 800));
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
}