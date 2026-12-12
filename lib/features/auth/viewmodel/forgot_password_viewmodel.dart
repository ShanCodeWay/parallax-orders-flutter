import 'package:flutter/foundation.dart';
import '../../../core/errors/app_exception.dart';
import '../repository/auth_repository.dart';

class ForgotPasswordViewModel extends ChangeNotifier {
  ForgotPasswordViewModel(this._repository);

  final AuthRepository _repository;

  bool isLoading = false;
  String? errorMessage;

  /// Returns true when the reset email was requested successfully.
  Future<bool> submit(String email) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _repository.sendPasswordReset(email.trim());
      return true;
    } on AppException catch (e) {
      errorMessage = e.message;
      return false;
    } catch (_) {
      errorMessage = 'Could not send the reset email. Please try again.';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}