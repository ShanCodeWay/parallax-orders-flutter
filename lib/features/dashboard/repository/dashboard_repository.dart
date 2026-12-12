import '../model/stats_model.dart';

class DashboardRepository {
  Future<StatsModel> fetchStats() async {
    // TODO: replace with a Dio call to the Postman mock server,
    // then return StatsModel.fromJson(response.data).
    await Future.delayed(const Duration(milliseconds: 600));
    return const StatsModel(
      ordersCount: 3100,
      deliveryCharge: 4800,
      invoiceValue: 234100,
      pendingInvoice: 122300,
      paidInvoice: 678700,
      approvedInvoice: 101100,
    );
  }
}