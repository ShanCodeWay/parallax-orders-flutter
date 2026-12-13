import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax_orders/core/errors/app_exception.dart';
import 'package:parallax_orders/features/auth/repository/auth_repository.dart';
import 'package:parallax_orders/features/auth/viewmodel/forgot_password_viewmodel.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repo;
  late ForgotPasswordViewModel vm;

  setUp(() {
    repo = MockAuthRepository();
    vm = ForgotPasswordViewModel(repo);
  });

  test('submit succeeds and trims the email', () async {
    when(() => repo.sendPasswordReset('a@b.com')).thenAnswer((_) async {});

    expect(await vm.submit(' a@b.com '), isTrue);
    expect(vm.errorMessage, isNull);
    expect(vm.isLoading, isFalse);
  });

  test('submit failure exposes the message', () async {
    when(() => repo.sendPasswordReset('a@b.com'))
        .thenThrow(const AppException('No internet connection.'));

    expect(await vm.submit('a@b.com'), isFalse);
    expect(vm.errorMessage, 'No internet connection.');
  });
}