// Quick check of every repository against the mock server.
// Run with: dart run tool/api_check.dart
// ignore_for_file: avoid_print
import 'package:parallax_orders/core/errors/app_exception.dart';
import 'package:parallax_orders/features/dashboard/repository/dashboard_repository.dart';
import 'package:parallax_orders/features/dashboard/repository/status_repository.dart';
import 'package:parallax_orders/features/orders/repository/orders_repository.dart';

Future<void> check(String name, Future<Object?> Function() run) async {
  try {
    final result = await run();
    final detail = result is List ? '${result.length} items' : 'ok';
    print('OK   $name ($detail)');
  } catch (e) {
    print('FAIL $name -> ${friendlyMessage(e)}');
  }
}

Future<void> main() async {
  final dashboard = DashboardRepository();
  final statuses = StatusRepository();
  final orders = OrdersRepository();
  const id = 'CFC0060300';

  await check('stats', dashboard.fetchStats);
  await check('status stats', statuses.fetchStatuses);
  await check('order counts', orders.fetchStatusCounts);
  await check('orders (all)', () => orders.fetchOrders());
  await check('orders (Partially Delivered)',
      () => orders.fetchOrders(status: 'Partially Delivered'));
  await check('order details', () => orders.fetchOrderDetails(id));
  await check('order history', () => orders.fetchOrderHistory(id));
  await check('invoice history', () => orders.fetchInvoiceHistory(id));
  await check('remarks', () => orders.fetchRemarks(id));
  await check('add remark', () => orders.addRemark(id, 'Test remark'));
  await check('invoices (Cancelled order, expect 0)',
      () => orders.fetchInvoiceHistory('CFC0060301'));
}