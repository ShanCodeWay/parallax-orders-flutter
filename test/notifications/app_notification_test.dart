import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_orders/features/notifications/model/app_notification.dart';

void main() {
  test('reads a shared remark notification from Firestore data', () {
    final n = AppNotification.fromJson('n1', <String, dynamic>{
      'type': 'remark_created',
      'title': 'New Remark on CFC0060300',
      'body': 'Merchant: Stock sold out',
      'orderId': 'CFC0060300',
      'userId': null,
      'isRead': false,
      'createdAt': '2026-12-13T17:10:40.000',
    });

    expect(n.id, 'n1');
    expect(n.isShared, isTrue);
    expect(n.orderNumber, 'CFC0060300');
    expect(n.createdAt, DateTime(2026, 12, 13, 17, 10, 40));
    expect(n.target.type, 'remark_created');
    expect(n.target.notificationId, 'n1');
    expect(n.target.canOpen, isTrue);
  });

  test('a shared notification is read per user, through readBy', () {
    final n = AppNotification.fromJson('n1', <String, dynamic>{
      'type': 'order_status',
      'title': 'T',
      'body': 'B',
      'orderId': 'CFC1',
      'userId': null,
      'isRead': true, // ignored for shared notifications
      'readBy': ['u1'],
    });

    expect(n.isReadBy('u1'), isTrue);
    expect(n.isReadBy('u2'), isFalse);
    expect(n.isReadBy(null), isFalse);
  });

  test('a personal notification is read through isRead', () {
    final unread = AppNotification.fromJson('n2', <String, dynamic>{
      'type': 'excel_created',
      'userId': 'u1',
      'isRead': false,
      'exportId': 'e1',
    });
    final read = AppNotification.fromJson('n3', <String, dynamic>{
      'type': 'excel_created',
      'userId': 'u1',
      'isRead': true,
    });

    expect(unread.isShared, isFalse);
    expect(unread.isReadBy('u1'), isFalse);
    expect(unread.target.exportId, 'e1');
    expect(read.isReadBy('u1'), isTrue);
  });

  test('missing fields fall back to safe defaults', () {
    final n = AppNotification.fromJson('n4', <String, dynamic>{});

    expect(n.type, 'unknown');
    expect(n.title, 'Notification');
    expect(n.body, '');
    expect(n.createdAt, isNull);
    expect(n.target.canOpen, isFalse);
  });
}