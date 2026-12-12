class OrderStatusCount {
  const OrderStatusCount({required this.label, required this.count});

  final String label;
  final int count;

  /// null means "no filter" (all orders).
  String? get filterStatus => label == 'All Orders' ? null : label;

  factory OrderStatusCount.fromJson(Map<String, dynamic> json) => OrderStatusCount(
        label: json['label'] as String,
        count: (json['count'] as num).toInt(),
      );
}