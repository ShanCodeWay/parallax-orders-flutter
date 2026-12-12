import 'package:flutter/foundation.dart';
import '../../../core/errors/app_exception.dart';
import '../repository/auth_repository.dart';

class LoginViewModel extends ChangeNotifier {
  LoginViewModel(this._repository);

  final AuthRepository _repository;

  bool rememberMe = true;
  bool isLoading = false;
  String? errorMessage;
  String initialEmail = '';

  /// Loads the saved Remember Me choice and email.
  Future<void> init() async {
    final saved = await _repository.loadRemembered();
    rememberMe = saved.remember;
    initialEmail = saved.email;
    notifyListeners();
  }

  void toggleRememberMe(bool value) {
    rememberMe = value;
    notifyListeners();
  }

  /// Returns true when login succeeds; otherwise sets [errorMessage].
  Future<bool> login(String email, String password) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _repository.login(email: email.trim(), password: password);
      await _repository.saveRemembered(remember: rememberMe, email: email.trim());
      return true;
    } on AppException catch (e) {
      errorMessage = e.message;
      return false;
    } catch (_) {
      errorMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}