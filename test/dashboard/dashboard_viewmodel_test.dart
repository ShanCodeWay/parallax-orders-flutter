import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax_orders/core/errors/app_exception.dart';
import 'package:parallax_orders/core/utils/load_state.dart';
import 'package:parallax_orders/features/dashboard/model/stats_model.dart';
import 'package:parallax_orders/features/dashboard/repository/dashboard_repository.dart';
import 'package:parallax_orders/features/dashboard/viewmodel/dashboard_viewmodel.dart';

class MockDashboardRepository extends Mock implements DashboardRepository {}

const stats = StatsModel(
  ordersCount: 3100,
  deliveryCharge: 4800,
  invoiceValue: 234100,
  pendingInvoice: 122300,
  paidInvoice: 678700,
  approvedInvoice: 101100,
);

void main() {
  late MockDashboardRepository repo;
  late DashboardViewModel vm;

  setUp(() {
    repo = MockDashboardRepository();
    vm = DashboardViewModel(repo);
  });

  test('starts in the loading state', () {
    expect(vm.state, LoadState.loading);
    expect(vm.stats, isNull);
  });

  test('load stores the stats and notifies twice (loading, done)', () async {
    when(() => repo.fetchStats()).thenAnswer((_) async => stats);
    var notified = 0;
    vm.addListener(() => notified++);

    await vm.load();

    expect(vm.state, LoadState.success);
    expect(vm.stats, stats);
    expect(notified, 2);
  });

  test('a friendly error message is shown as is', () async {
    when(() => repo.fetchStats()).thenThrow(const AppException('No internet connection.'));

    await vm.load();

    expect(vm.state, LoadState.error);
    expect(vm.errorMessage, 'No internet connection.');
  });

  test('an unexpected error uses the fallback message', () async {
    when(() => repo.fetchStats()).thenThrow(Exception('boom'));

    await vm.load();

    expect(vm.state, LoadState.error);
    expect(vm.errorMessage, 'Could not load the dashboard. Please try again.');
  });

  test('retrying after an error can succeed', () async {
    when(() => repo.fetchStats()).thenThrow(Exception('boom'));
    await vm.load();
    expect(vm.state, LoadState.error);

    when(() => repo.fetchStats()).thenAnswer((_) async => stats);
    await vm.load();

    expect(vm.state, LoadState.success);
  });
}