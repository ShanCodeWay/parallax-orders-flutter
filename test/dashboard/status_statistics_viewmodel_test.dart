import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax_orders/core/errors/app_exception.dart';
import 'package:parallax_orders/core/utils/load_state.dart';
import 'package:parallax_orders/features/dashboard/model/status_stat_model.dart';
import 'package:parallax_orders/features/dashboard/repository/status_repository.dart';
import 'package:parallax_orders/features/dashboard/viewmodel/status_statistics_viewmodel.dart';

class MockStatusRepository extends Mock implements StatusRepository {}

List<StatusStatModel> statuses(int count) => List.generate(
      count,
      (i) => StatusStatModel(
        name: 'Status $i',
        orderCount: i,
        deliveryCharge: i * 100.0,
        ratio: i * 10.0,
      ),
    );

void main() {
  late MockStatusRepository repo;
  late StatusStatisticsViewModel vm;

  setUp(() {
    repo = MockStatusRepository();
    vm = StatusStatisticsViewModel(repo);
  });

  test('shows the first 6 statuses and offers "see more" for 8', () async {
    when(() => repo.fetchStatuses()).thenAnswer((_) async => statuses(8));
    await vm.load();

    expect(vm.state, LoadState.success);
    expect(vm.visible, hasLength(6));
    expect(vm.hasMore, isTrue);
  });

  test('showMore reveals every status', () async {
    when(() => repo.fetchStatuses()).thenAnswer((_) async => statuses(8));
    await vm.load();

    vm.showMore();

    expect(vm.visible, hasLength(8));
    expect(vm.hasMore, isFalse);
  });

  test('no "see more" when there are 6 or fewer', () async {
    when(() => repo.fetchStatuses()).thenAnswer((_) async => statuses(4));
    await vm.load();

    expect(vm.visible, hasLength(4));
    expect(vm.hasMore, isFalse);
  });

  test('the first tile starts expanded and only one tile is open at a time', () async {
    when(() => repo.fetchStatuses()).thenAnswer((_) async => statuses(8));
    await vm.load();
    expect(vm.expandedIndex, 0);

    vm.toggle(2);
    expect(vm.expandedIndex, 2);

    vm.toggle(2);
    expect(vm.expandedIndex, isNull);
  });

  test('a failed load shows the fallback message', () async {
    when(() => repo.fetchStatuses()).thenThrow(Exception('boom'));
    await vm.load();

    expect(vm.state, LoadState.error);
    expect(vm.errorMessage, 'Could not load status statistics. Please try again.');
  });

  test('a friendly error is passed through', () async {
    when(() => repo.fetchStatuses()).thenThrow(const AppException('Server is busy.'));
    await vm.load();

    expect(vm.errorMessage, 'Server is busy.');
  });
}