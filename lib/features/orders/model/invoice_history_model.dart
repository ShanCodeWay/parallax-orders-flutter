class InvoiceHistoryModel {
  const InvoiceHistoryModel({
    required this.status,
    required this.amount,
    required this.userName,
    required this.userRole,
  });

  final String status;
  final String amount; // e.g. "LKR 804"
  final String userName;
  final String userRole;

  factory InvoiceHistoryModel.fromJson(Map<String, dynamic> json) => InvoiceHistoryModel(
        status: json['status'] as String,
        amount: json['amount'] as String,
        userName: json['userName'] as String,
        userRole: json['userRole'] as String,
      );
}