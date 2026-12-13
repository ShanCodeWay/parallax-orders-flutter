import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax_orders/core/errors/app_exception.dart';
import 'package:parallax_orders/features/auth/model/user_model.dart';
import 'package:parallax_orders/features/auth/repository/auth_repository.dart';
import 'package:parallax_orders/features/auth/viewmodel/login_viewmodel.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repo;
  late LoginViewModel vm;

  setUp(() {
    repo = MockAuthRepository();
    vm = LoginViewModel(repo);
  });

  test('successful login trims the email and saves Remember Me', () async {
    when(() => repo.login(email: 'a@b.com', password: 'secret1'))
        .thenAnswer((_) async => const UserModel(id: '1', email: 'a@b.com'));
    when(() => repo.saveRemembered(remember: true, email: 'a@b.com'))
        .thenAnswer((_) async {});

    final ok = await vm.login('  a@b.com ', 'secret1');

    expect(ok, isTrue);
    expect(vm.errorMessage, isNull);
    expect(vm.isLoading, isFalse);
    verify(() => repo.saveRemembered(remember: true, email: 'a@b.com')).called(1);
  });

  test('unchecked Remember Me is passed through', () async {
    when(() => repo.login(email: 'a@b.com', password: 'secret1'))
        .thenAnswer((_) async => const UserModel(id: '1', email: 'a@b.com'));
    when(() => repo.saveRemembered(remember: false, email: 'a@b.com'))
        .thenAnswer((_) async {});

    vm.toggleRememberMe(false);
    await vm.login('a@b.com', 'secret1');

    verify(() => repo.saveRemembered(remember: false, email: 'a@b.com')).called(1);
  });

  test('failed login shows the friendly message and saves nothing', () async {
    when(() => repo.login(email: 'a@b.com', password: 'bad'))
        .thenThrow(const AppException('Incorrect email or password.'));

    final ok = await vm.login('a@b.com', 'bad');

    expect(ok, isFalse);
    expect(vm.errorMessage, 'Incorrect email or password.');
    expect(vm.isLoading, isFalse);
    verifyNever(() => repo.saveRemembered(remember: true, email: 'a@b.com'));
  });

  test('an unexpected error becomes a generic message', () async {
    when(() => repo.login(email: 'a@b.com', password: 'x'))
        .thenThrow(Exception('boom'));

    final ok = await vm.login('a@b.com', 'x');

    expect(ok, isFalse);
    expect(vm.errorMessage, 'Something went wrong. Please try again.');
  });
}