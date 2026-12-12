import 'package:intl/intl.dart';

class OrderHistoryModel {
  const OrderHistoryModel({
    required this.status,
    required this.description,
    required this.userName,
    required this.userRole,
  });

  final String status;
  final String description;
  final String userName;
  final String userRole;

  factory OrderHistoryModel.fromJson(Map<String, dynamic> json) => OrderHistoryModel(
        status: json['status'] as String,
        description: json['description'] as String,
        userName: json['userName'] as String,
        userRole: json['userRole'] as String,
      );
}