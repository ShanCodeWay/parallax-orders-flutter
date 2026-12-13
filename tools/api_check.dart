// Checks the Postman mock endpoints the app still uses.
// Run with: dart run tools/api_check.dart
// ignore_for_file: avoid_print
import 'package:parallax_orders/core/constants/api_constants.dart';
import 'package:parallax_orders/core/errors/app_exception.dart';
import 'package:parallax_orders/core/network/api_client.dart';
import 'package:parallax_orders/features/dashboard/repository/dashboard_repository.dart';
import 'package:parallax_orders/features/dashboard/repository/status_repository.dart';
import 'package:parallax_orders/features/orders/model/order_status_count.dart';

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
  await check('stats', DashboardRepository().fetchStats);
  await check('status stats', StatusRepository().fetchStatuses);
  await check(
    'order counts',
    () => ApiClient.shared.getList(ApiConstants.orderCounts, OrderStatusCount.fromJson),
  );
}