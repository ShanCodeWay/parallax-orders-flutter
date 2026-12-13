import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_orders/core/services/notification_target.dart';

void main() {
  test('reads a remark push (every data value is a string)', () {
    final t = NotificationTarget.fromData({
      'type': 'remark_created',
      'notificationId': 'n1',
      'orderId': 'CFC0060300',
      'remarkId': 'r1',
    });

    expect(t.type, 'remark_created');
    expect(t.orderNumber, 'CFC0060300');
    expect(t.exportId, isNull);
    expect(t.notificationId, 'n1');
    expect(t.canOpen, isTrue);
  });

  test('empty strings in the push become null', () {
    final t = NotificationTarget.fromData({
      'type': 'excel_created',
      'orderId': '',
      'exportId': 'e1',
      'notificationId': '',
    });

    expect(t.orderNumber, isNull);
    expect(t.exportId, 'e1');
    expect(t.notificationId, isNull);
    expect(t.canOpen, isTrue);
  });

  test('still understands the older orderNumber key', () {
    final t = NotificationTarget.fromData({'type': 'order_status', 'orderNumber': 'CFC1'});
    expect(t.orderNumber, 'CFC1');
  });

  test('an export notification without an export id cannot be opened', () {
    expect(NotificationTarget.fromData({'type': 'excel_created'}).canOpen, isFalse);
  });

  test('a notification with no order cannot be opened', () {
    expect(NotificationTarget.fromData({'type': 'order_status'}).canOpen, isFalse);
    expect(NotificationTarget.fromData(const {}).type, 'unknown');
  });

  test('cleanText trims and drops empty values', () {
    expect(cleanText('  hi '), 'hi');
    expect(cleanText('   '), isNull);
    expect(cleanText(null), isNull);
    expect(cleanText(5), isNull);
  });
}