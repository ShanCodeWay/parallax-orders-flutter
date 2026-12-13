import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_orders/core/services/order_notification.dart';

void main() {
  test('uses the title, body and data sent with the push', () {
    final n = OrderNotification.fromParts(
      title: 'Order CFC0060300 updated',
      body: 'Status changed to Delivered',
      data: {'orderNumber': 'CFC0060300', 'status': 'Delivered'},
    );

    expect(n.title, 'Order CFC0060300 updated');
    expect(n.body, 'Status changed to Delivered');
    expect(n.orderNumber, 'CFC0060300');
    expect(n.status, 'Delivered');
  });

  test('reads the order from the orderId key used by the Cloud Functions', () {
    final n = OrderNotification.fromParts(
      data: {'orderId': 'CFC0060302', 'status': 'Cancelled'},
    );

    expect(n.orderNumber, 'CFC0060302');
    expect(n.title, 'Order CFC0060302 updated');
    expect(n.body, 'Status changed to Cancelled');
  });

  test('builds a title and body from the data when they are missing', () {
    final n = OrderNotification.fromParts(
      data: {'orderNumber': 'CFC0060301', 'status': 'Cancelled'},
    );

    expect(n.title, 'Order CFC0060301 updated');
    expect(n.body, 'Status changed to Cancelled');
  });

  test('falls back to generic text when there is no data at all', () {
    final n = OrderNotification.fromParts(title: '  ', body: '');

    expect(n.title, 'Order update');
    expect(n.body, 'An order was updated.');
    expect(n.orderNumber, isNull);
  });
}