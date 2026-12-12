class OrderModel {
  const OrderModel({required this.orderNumber, required this.status});

  final String orderNumber;
  final String status;

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
        orderNumber: json['orderNumber'] as String,
        status: json['status'] as String,
      );
}