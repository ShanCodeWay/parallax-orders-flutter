import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax_orders/core/errors/app_exception.dart';
import 'package:parallax_orders/core/utils/load_state.dart';
import 'package:parallax_orders/features/orders/model/invoice_history_model.dart';
import 'package:parallax_orders/features/orders/model/order_details_model.dart';
import 'package:parallax_orders/features/orders/model/order_history_model.dart';
import 'package:parallax_orders/features/orders/model/remark_model.dart';
import 'package:parallax_orders/features/orders/repository/orders_repository.dart';
import 'package:parallax_orders/features/orders/viewmodel/order_details_viewmodel.dart';

class MockOrdersRepository extends Mock implements OrdersRepository {}

const id = 'CFC0060300';

OrderDetailsModel details({double cod = 250}) => OrderDetailsModel(
      orderNumber: id,
      cod: cod,
      weightKg: 1,
      createdAt: DateTime(2023, 6, 2, 14, 49),
      merchantName: 'Iphone Store',
      merchantCode: 'MC-0002',
      pickupAddress: '280, Duplication Road, Colombo',
      originCity: 'Nugegoda',
      originWarehouse: 'Trans Express',
      customerName: 'Mr. John Deo',
      customerCity: 'Nugegoda',
      customerEmail: 'john@gmail.com',
      customerPhone: '0777678340',
      destinationCity: 'Colombo 01',
      destinationWarehouse: 'Trans Express',
    );

RemarkModel remark(String text) => RemarkModel(
      remarkedBy: 'Merchant',
      remark: text,
      tags: const [],
      date: DateTime(2023, 6, 8, 20, 28),
      readBy: 0,
    );

void main() {
  late MockOrdersRepository repo;

  setUp(() {
    repo = MockOrdersRepository();
    when(() => repo.fetchOrderDetails(id)).thenAnswer((_) async => details());
    when(() => repo.fetchOrderHistory(id)).thenAnswer(
      (_) async => const [
        OrderHistoryModel(
          status: 'Delivered',
          description: 'Collected COD',
          userName: 'Demo Admin',
          userRole: 'Super Admin',
        ),
      ],
    );
    when(() => repo.fetchInvoiceHistory(id)).thenAnswer(
      (_) async => const [
        InvoiceHistoryModel(
          status: 'Approved',
          amount: 'LKR 804',
          userName: 'Demo Admin',
          userRole: 'Super Admin',
        ),
      ],
    );
    when(() => repo.fetchRemarks(id)).thenAnswer((_) async => [remark('Stock sold out')]);
  });

  group('loading', () {
    test('loads details, history, invoices and remarks together', () async {
      final vm = OrderDetailsViewModel(repo, id);

      await vm.load();

      expect(vm.state, LoadState.success);
      expect(vm.details?.orderNumber, id);
      expect(vm.orderHistory, hasLength(1));
      expect(vm.invoiceHistory, hasLength(1));
      expect(vm.remarks, hasLength(1));
    });

    test('a failure shows the friendly message', () async {
      when(() => repo.fetchOrderHistory(id))
          .thenThrow(const AppException('No internet connection.'));
      final vm = OrderDetailsViewModel(repo, id);

      await vm.load();

      expect(vm.state, LoadState.error);
      expect(vm.errorMessage, 'No internet connection.');
    });
  });

  group('navigation inside the dialog', () {
    test('opens on the details page by default', () {
      final vm = OrderDetailsViewModel(repo, id);
      expect(vm.showTabs, isFalse);
    });

    test('an initial tab opens the tabs page on that tab', () {
      final vm = OrderDetailsViewModel(
        repo,
        id,
        initialTab: OrderDetailsViewModel.remarksTab,
      );
      expect(vm.showTabs, isTrue);
      expect(vm.selectedTab, OrderDetailsViewModel.remarksTab);
    });

    test('openTabs, selectTab and backToDetails switch pages', () {
      final vm = OrderDetailsViewModel(repo, id);

      vm.openTabs();
      expect(vm.showTabs, isTrue);

      vm.selectTab(1);
      expect(vm.selectedTab, 1);

      vm.backToDetails();
      expect(vm.showTabs, isFalse);
    });
  });

  group('addRemark', () {
    test('trims the text, saves it and appends the remark', () async {
      when(() => repo.addRemark(id, 'Hello')).thenAnswer((_) async => remark('Hello'));
      final vm = OrderDetailsViewModel(repo, id);
      await vm.load();

      final ok = await vm.addRemark('  Hello  ');

      expect(ok, isTrue);
      expect(vm.remarks, hasLength(2));
      expect(vm.remarks.last.remark, 'Hello');
      expect(vm.isSaving, isFalse);
    });

    test('a blank remark is rejected without calling the server', () async {
      final fresh = MockOrdersRepository();
      final vm = OrderDetailsViewModel(fresh, id);

      final ok = await vm.addRemark('   ');

      expect(ok, isFalse);
      verifyNoMoreInteractions(fresh);
    });

    test('a failed save returns false and keeps the list unchanged', () async {
      when(() => repo.addRemark(id, 'Hello'))
          .thenThrow(const AppException('No connection.'));
      final vm = OrderDetailsViewModel(repo, id);
      await vm.load();

      final ok = await vm.addRemark('Hello');

      expect(ok, isFalse);
      expect(vm.remarks, hasLength(1));
      expect(vm.isSaving, isFalse);
    });
  });

  group('OrderDetailsModel labels', () {
    test('formats COD, weight and created date for the screen', () {
      final d = details();
      expect(d.codLabel, 'Rs.250');
      expect(d.weightLabel, '1kg');
      expect(d.createdLabel, '02/06/2023 14:49');
    });

    test('keeps decimals when the amount is not whole', () {
      expect(details(cod: 250.5).codLabel, 'Rs.250.5');
    });
  });
}