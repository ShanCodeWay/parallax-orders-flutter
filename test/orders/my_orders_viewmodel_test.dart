import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax_orders/core/utils/load_state.dart';
import 'package:parallax_orders/features/orders/model/order_status_count.dart';
import 'package:parallax_orders/features/orders/repository/orders_repository.dart';
import 'package:parallax_orders/features/orders/viewmodel/my_orders_viewmodel.dart';

class MockOrdersRepository extends Mock implements OrdersRepository {}

void main() {
  late MockOrdersRepository repo;
  late MyOrdersViewModel vm;

  setUp(() {
    repo = MockOrdersRepository();
    vm = MyOrdersViewModel(repo);
  });

  test('load stores the status counts', () async {
    when(() => repo.fetchStatusCounts()).thenAnswer(
      (_) async => const [
        OrderStatusCount(label: 'All Orders', count: 3100),
        OrderStatusCount(label: 'Draft', count: 3100),
      ],
    );

    await vm.load();

    expect(vm.state, LoadState.success);
    expect(vm.counts, hasLength(2));
    expect(vm.counts.first.label, 'All Orders');
  });

  test('"All Orders" has no filter, other labels filter by their name', () {
    const all = OrderStatusCount(label: 'All Orders', count: 1);
    const draft = OrderStatusCount(label: 'Draft', count: 1);

    expect(all.filterStatus, isNull);
    expect(draft.filterStatus, 'Draft');
  });

  test('a failed load shows the fallback message', () async {
    when(() => repo.fetchStatusCounts()).thenThrow(Exception('boom'));

    await vm.load();

    expect(vm.state, LoadState.error);
    expect(vm.errorMessage, 'Could not load orders. Please try again.');
  });
}