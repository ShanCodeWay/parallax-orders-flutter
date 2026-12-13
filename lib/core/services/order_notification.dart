import 'notification_target.dart';

/// What the user sees for one update.
/// Kept free of Firebase types so it can be unit tested.
class OrderNotification {
  const OrderNotification({
    required this.title,
    required this.body,
    this.orderNumber,
    this.status,
  });

  final String title;
  final String body;

  /// Order the push is about.
  final String? orderNumber;
  final String? status;

  /// Builds the notification from the parts of a push message.
  /// Missing title or body fall back to text made from the data fields.
  factory OrderNotification.fromParts({
    String? title,
    String? body,
    Map<String, dynamic> data = const {},
  }) {
    final order = cleanText(data['orderId']) ?? cleanText(data['orderNumber']);
    final status = cleanText(data['status']);
    final hasTitle = title != null && title.trim().isNotEmpty;
    final hasBody = body != null && body.trim().isNotEmpty;

    return OrderNotification(
      title: hasTitle ? title : (order == null ? 'Order update' : 'Order $order updated'),
      body: hasBody ? body : (status == null ? 'An order was updated.' : 'Status changed to $status'),
      orderNumber: order,
      status: status,
    );
  }
}