import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_orders/features/auth/repository/auth_repository.dart';
import 'package:parallax_orders/features/auth/viewmodel/login_viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('login succeeds with valid credentials', () async {
    final vm = LoginViewModel(AuthRepository());
    expect(await vm.login('merchant@mail.com', 'secret1'), isTrue);
    expect(vm.errorMessage, isNull);
    expect(vm.isLoading, isFalse);
  });

  test('login fails with a short password and sets an error', () async {
    final vm = LoginViewModel(AuthRepository());
    expect(await vm.login('merchant@mail.com', '123'), isFalse);
    expect(vm.errorMessage, isNotNull);
  });
}