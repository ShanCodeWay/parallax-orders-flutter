class StatusStatModel {
  const StatusStatModel({
    required this.name,
    required this.orderCount,
    required this.deliveryCharge,
    required this.ratio,
  });

  final String name;
  final int orderCount;
  final double deliveryCharge;
  final double ratio; // percentage, e.g. 67

  factory StatusStatModel.fromJson(Map<String, dynamic> json) => StatusStatModel(
        name: json['name'] as String,
        orderCount: (json['orderCount'] as num).toInt(),
        deliveryCharge: (json['deliveryCharge'] as num).toDouble(),
        ratio: (json['ratio'] as num).toDouble(),
      );
}