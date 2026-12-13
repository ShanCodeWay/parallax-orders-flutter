import '../../../core/services/notification_target.dart';

/// One notification written by the Cloud Functions to the "notifications" collection.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    this.orderNumber,
    this.exportId,
    this.userId,
    this.isRead = false,
    this.readBy = const [],
    this.createdAt,
  });

  final String id;

  /// remark_created, excel_created or order_status.
  final String type;
  final String title;
  final String body;
  final String? orderNumber;
  final String? exportId;

  /// null means the notification is shared by everyone.
  final String? userId;
  final bool isRead;

  /// Users who have read a shared notification.
  final List<String> readBy;
  final DateTime? createdAt;

  bool get isShared => userId == null;

  /// A personal notification uses [isRead]. A shared one cannot, because one
  /// flag would be read for everybody, so each user is added to [readBy].
  bool isReadBy(String? uid) => isShared ? (uid != null && readBy.contains(uid)) : isRead;

  NotificationTarget get target => NotificationTarget(
        type: type,
        orderNumber: orderNumber,
        exportId: exportId,
        notificationId: id,
      );

  /// [json] must have Timestamps already converted to ISO strings.
  factory AppNotification.fromJson(String id, Map<String, dynamic> json) => AppNotification(
        id: id,
        type: cleanText(json['type']) ?? 'unknown',
        title: cleanText(json['title']) ?? 'Notification',
        body: cleanText(json['body']) ?? '',
        orderNumber: cleanText(json['orderId']),
        exportId: cleanText(json['exportId']),
        userId: cleanText(json['userId']),
        isRead: json['isRead'] as bool? ?? false,
        readBy: List<String>.from((json['readBy'] as List?) ?? const []),
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
      );
}