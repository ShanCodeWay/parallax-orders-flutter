import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../model/invoice_history_model.dart';
import '../model/order_details_model.dart';
import '../model/order_history_model.dart';
import '../model/order_model.dart';
import '../model/order_status_count.dart';
import '../model/remark_model.dart';

class OrdersRepository {
  OrdersRepository({ApiClient? api}) : _api = api ?? ApiClient.shared;

  final ApiClient _api;

  Future<List<OrderStatusCount>> fetchStatusCounts() =>
      _api.getList(ApiConstants.orderCounts, OrderStatusCount.fromJson);

  /// [status] null means all orders, e.g. 'Confirmed' or 'Partially Delivered'.
  Future<List<OrderModel>> fetchOrders({String? status}) =>
      _api.getList(ApiConstants.ordersByStatus(status), OrderModel.fromJson);

  Future<OrderDetailsModel> fetchOrderDetails(String orderNumber) => _api.getObject(
        ApiConstants.orderDetails(orderNumber),
        OrderDetailsModel.fromJson,
      );

  Future<List<OrderHistoryModel>> fetchOrderHistory(String orderNumber) =>
      _api.getList(ApiConstants.orderHistory(orderNumber), OrderHistoryModel.fromJson);

  Future<List<InvoiceHistoryModel>> fetchInvoiceHistory(String orderNumber) =>
      _api.getList(ApiConstants.orderInvoices(orderNumber), InvoiceHistoryModel.fromJson);

  Future<List<RemarkModel>> fetchRemarks(String orderNumber) =>
      _api.getList(ApiConstants.orderRemarks(orderNumber), RemarkModel.fromJson);

  /// Sends a new remark to the server and returns it for display.
  Future<RemarkModel> addRemark(String orderNumber, String text) async {
    final saved = await _api.postObject(
      ApiConstants.orderRemarks(orderNumber),
      {'remark': text, 'tags': <String>[]},
      RemarkModel.fromJson,
    );
    // The mock server always returns the same example, so show the text the
    // user actually typed. A real backend would return it unchanged.
    return RemarkModel(
      remarkedBy: saved.remarkedBy,
      remark: text,
      tags: saved.tags,
      date: DateTime.now(),
      readBy: saved.readBy,
    );
  }
}