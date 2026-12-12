import 'package:intl/intl.dart';

class OrderDetailsModel {
  const OrderDetailsModel({
    required this.orderNumber,
    required this.cod,
    required this.weightKg,
    required this.createdAt,
    required this.merchantName,
    required this.merchantCode,
    required this.pickupAddress,
    required this.originCity,
    required this.originWarehouse,
    required this.customerName,
    required this.customerCity,
    required this.customerEmail,
    required this.customerPhone,
    required this.destinationCity,
    required this.destinationWarehouse,
  });

  final String orderNumber;
  final double cod;
  final double weightKg;
  final DateTime createdAt;

  final String merchantName;
  final String merchantCode;
  final String pickupAddress;
  final String originCity;
  final String originWarehouse;

  final String customerName;
  final String customerCity;
  final String customerEmail;
  final String customerPhone;
  final String destinationCity;
  final String destinationWarehouse;

  String get codLabel => 'Rs.${_trim(cod)}';
  String get weightLabel => '${_trim(weightKg)}kg';
  String get createdLabel => DateFormat('dd/MM/yyyy HH:mm').format(createdAt);

  static String _trim(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  factory OrderDetailsModel.fromJson(Map<String, dynamic> json) => OrderDetailsModel(
        orderNumber: json['orderNumber'] as String,
        cod: (json['cod'] as num).toDouble(),
        weightKg: (json['weightKg'] as num).toDouble(),
        createdAt: DateTime.parse(json['createdAt'] as String),
        merchantName: json['merchantName'] as String,
        merchantCode: json['merchantCode'] as String,
        pickupAddress: json['pickupAddress'] as String,
        originCity: json['originCity'] as String,
        originWarehouse: json['originWarehouse'] as String,
        customerName: json['customerName'] as String,
        customerCity: json['customerCity'] as String,
        customerEmail: json['customerEmail'] as String,
        customerPhone: json['customerPhone'] as String,
        destinationCity: json['destinationCity'] as String,
        destinationWarehouse: json['destinationWarehouse'] as String,
      );
}