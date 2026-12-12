import '../model/order_model.dart';
import '../model/order_status_count.dart';
import '../model/invoice_history_model.dart';
import '../model/order_history_model.dart';
import '../model/remark_model.dart';
import '../model/order_details_model.dart';

class OrdersRepository {
  static const _statuses = [
    'Confirmed', 'Cancelled', 'Delivered', 'Draft',
    'Partially Delivered', 'Rescheduled', 'Failed To Deliver',
  ];

  Future<List<OrderStatusCount>> fetchStatusCounts() async {
    // TODO: replace with a Dio call to the Postman mock server.
    await Future.delayed(const Duration(milliseconds: 500));
    return const [
      OrderStatusCount(label: 'All Orders', count: 3100),
      OrderStatusCount(label: 'Draft', count: 3100),
      OrderStatusCount(label: 'Confirmed', count: 234100),
      OrderStatusCount(label: 'Cancelled', count: 122300),
      OrderStatusCount(label: 'Delivered', count: 678700),
      OrderStatusCount(label: 'Partially Delivered', count: 101100),
      OrderStatusCount(label: 'Rescheduled', count: 678700),
      OrderStatusCount(label: 'Failed To Deliver', count: 101100),
    ];
  }


  // Remarks added during this app session (replace with POST to the mock server).
  static final Map<String, List<RemarkModel>> _addedRemarks = {};

  Future<List<OrderHistoryModel>> fetchOrderHistory(String orderNumber) async {
    // TODO: replace with a Dio call.
    await Future.delayed(const Duration(milliseconds: 400));
    const desc = 'Collected COD Rs. 250.00. Rider: Test 09 Rider';
    return const [
      OrderHistoryModel(status: 'Delivered', description: desc, userName: 'Demo Admin', userRole: 'Super Admin'),
      OrderHistoryModel(status: 'Assigned to destination rider', description: desc, userName: 'Demo Admin', userRole: 'Super Admin'),
      OrderHistoryModel(status: 'Received to origin warehouse', description: desc, userName: 'Demo Admin', userRole: 'Super Admin'),
      OrderHistoryModel(status: 'Received to origin warehouse', description: desc, userName: 'Demo Admin', userRole: 'Super Admin'),
    ];
  }


  Future<OrderDetailsModel> fetchOrderDetails(String orderNumber) async {
    // TODO: replace with a Dio call, e.g. GET /orders/{id}.
    await Future.delayed(const Duration(milliseconds: 400));
    return OrderDetailsModel(
      orderNumber: orderNumber,
      cod: 250,
      weightKg: 1,
      createdAt: DateTime(2023, 6, 2, 14, 49),
      merchantName: 'Iphone Store',
      merchantCode: 'MC-0002',
      pickupAddress: '280, Duplication Road, Colombo',
      originCity: 'Nugegoda',
      originWarehouse: 'Trans Express',
      customerName: 'Mr. john Deo',
      customerCity: 'Nugegoda',
      customerEmail: 'john@gmail.com',
      customerPhone: '0777678340',
      destinationCity: 'Colombo 01',
      destinationWarehouse: 'Trans Express',
    );
  }

  
  Future<List<InvoiceHistoryModel>> fetchInvoiceHistory(String orderNumber) async {
    // TODO: replace with a Dio call.
    await Future.delayed(const Duration(milliseconds: 400));
    const base = ['Approved', 'Deposited', 'Pending'];
    return [
      for (final s in base)
        InvoiceHistoryModel(
          status: s,
          amount: 'LKR 804',
          userName: 'Demo Admin',
          userRole: 'Super Admin',
        ),
    ];
  }

  Future<List<RemarkModel>> fetchRemarks(String orderNumber) async {
    // TODO: replace with a Dio call.
    await Future.delayed(const Duration(milliseconds: 400));
    return [
      RemarkModel(
        remarkedBy: 'Mr. John Deo',
        remark: 'Stock sold out',
        tags: const [],
        date: DateTime(2023, 6, 8, 20, 28),
        readBy: 1,
      ),
      RemarkModel(
        remarkedBy: 'Mr. Emma Deo',
        remark: 'Stock sold out',
        tags: const [],
        date: DateTime(2023, 6, 4, 20, 28),
        readBy: 2,
      ),
      RemarkModel(
        remarkedBy: 'Mr. John Deo',
        remark: 'Stock sold out',
        tags: const [],
        date: DateTime(2023, 6, 11, 20, 28),
        readBy: 2,
      ),
      ...?_addedRemarks[orderNumber],
    ];
  }

  Future<RemarkModel> addRemark(String orderNumber, String text) async {
    // TODO: replace with a POST to the mock server; use the logged-in user's name.
    await Future.delayed(const Duration(milliseconds: 400));
    final remark = RemarkModel(
      remarkedBy: 'Merchant',
      remark: text,
      tags: const [],
      date: DateTime.now(),
      readBy: 0,
    );
    _addedRemarks.putIfAbsent(orderNumber, () => []).add(remark);
    return remark;
  }


  Future<List<OrderModel>> fetchOrders({String? status}) async {
    // TODO: replace with a Dio call, e.g. GET /orders?status=...
    await Future.delayed(const Duration(milliseconds: 500));
    final all = List.generate(
      14,
      (i) => OrderModel(
        orderNumber: 'CFC${(60300 + i).toString().padLeft(7, '0')}',
        status: _statuses[i % _statuses.length],
      ),
    );
    if (status == null) return all;
    return all.where((o) => o.status.toLowerCase() == status.toLowerCase()).toList();
  }
}