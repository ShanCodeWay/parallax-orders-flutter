import '../model/status_stat_model.dart';

class StatusRepository {
  Future<List<StatusStatModel>> fetchStatuses() async {
    // TODO: replace with a Dio call to the mock server.
    await Future.delayed(const Duration(milliseconds: 500));
    return const [
      StatusStatModel(name: 'Pickup Rider Assigned', orderCount: 76, deliveryCharge: 50371.50, ratio: 67),
      StatusStatModel(name: 'Picked Up', orderCount: 54, deliveryCharge: 32100.00, ratio: 48),
      StatusStatModel(name: 'Confirmed', orderCount: 120, deliveryCharge: 80250.75, ratio: 82),
      StatusStatModel(name: 'Cancelled', orderCount: 12, deliveryCharge: 6400.00, ratio: 9),
      StatusStatModel(name: 'Delivered', orderCount: 310, deliveryCharge: 190800.25, ratio: 91),
      StatusStatModel(name: 'Partially Delivered', orderCount: 18, deliveryCharge: 9800.00, ratio: 15),
      StatusStatModel(name: 'Returned', orderCount: 21, deliveryCharge: 11200.00, ratio: 17),
      StatusStatModel(name: 'Rescheduled', orderCount: 9, deliveryCharge: 4300.00, ratio: 7),
    ];
  }
}