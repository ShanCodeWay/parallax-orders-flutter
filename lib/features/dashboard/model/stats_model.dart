class StatsModel {
  const StatsModel({
    required this.ordersCount,
    required this.deliveryCharge,
    required this.invoiceValue,
    required this.pendingInvoice,
    required this.paidInvoice,
    required this.approvedInvoice,
  });

  final double ordersCount;
  final double deliveryCharge;
  final double invoiceValue;
  final double pendingInvoice;
  final double paidInvoice;
  final double approvedInvoice;

  factory StatsModel.fromJson(Map<String, dynamic> json) => StatsModel(
        ordersCount: (json['ordersCount'] as num).toDouble(),
        deliveryCharge: (json['deliveryCharge'] as num).toDouble(),
        invoiceValue: (json['invoiceValue'] as num).toDouble(),
        pendingInvoice: (json['pendingInvoice'] as num).toDouble(),
        paidInvoice: (json['paidInvoice'] as num).toDouble(),
        approvedInvoice: (json['approvedInvoice'] as num).toDouble(),
      );
}