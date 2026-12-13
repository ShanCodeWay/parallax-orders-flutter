/// Trims a value from push data or Firestore; empty text becomes null.
/// (FCM data values are always strings, and missing ones arrive as "".)
String? cleanText(Object? value) {
  final text = value is String ? value.trim() : '';
  return text.isEmpty ? null : text;
}

/// Where a notification should take the user. Built from the data of a push
/// message or of a Firestore notification document: both use the same keys.
class NotificationTarget {
  const NotificationTarget({
    required this.type,
    this.orderNumber,
    this.exportId,
    this.notificationId,
  });

  /// remark_created, excel_created or order_status.
  final String type;
  final String? orderNumber;
  final String? exportId;
  final String? notificationId;

  factory NotificationTarget.fromData(Map<String, dynamic> data) => NotificationTarget(
        type: cleanText(data['type']) ?? 'unknown',
        orderNumber: cleanText(data['orderId']) ?? cleanText(data['orderNumber']),
        exportId: cleanText(data['exportId']),
        notificationId: cleanText(data['notificationId']),
      );

  /// True when there is a screen to open.
  bool get canOpen => type == 'excel_created' ? exportId != null : orderNumber != null;
}