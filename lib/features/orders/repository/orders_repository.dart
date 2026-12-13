import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../model/invoice_history_model.dart';
import '../model/order_details_model.dart';
import '../model/order_history_model.dart';
import '../model/order_model.dart';
import '../model/order_status_count.dart';
import '../model/remark_model.dart';

/// Orders data.
/// - Status counts (static reporting numbers) come from the Postman mock server.
/// - Orders, details, history, invoices and remarks live in Firestore.
class OrdersRepository {
  OrdersRepository({
    ApiClient? api,
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _api = api ?? ApiClient.shared,
        _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final ApiClient _api;
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _orders => _db.collection('orders');

  // ---------- mock server ----------

  Future<List<OrderStatusCount>> fetchStatusCounts() =>
      _api.getList(ApiConstants.orderCounts, OrderStatusCount.fromJson);

  // ---------- Firestore ----------

  /// [status] null means all orders, e.g. 'Confirmed' or 'Partially Delivered'.
  Future<List<OrderModel>> fetchOrders({String? status}) => _guard(() async {
        final Query<Map<String, dynamic>> query =
            status == null ? _orders : _orders.where('status', isEqualTo: status);
        final snapshot = await query.get();
        return snapshot.docs
            .map((doc) => OrderModel.fromJson(_asJson(doc.data())))
            .toList()
          ..sort((a, b) => a.orderNumber.compareTo(b.orderNumber));
      });

  Future<OrderDetailsModel> fetchOrderDetails(String orderNumber) => _guard(() async {
        final data = await _orderData(orderNumber);
        return OrderDetailsModel.fromJson(data);
      });

  Future<List<OrderHistoryModel>> fetchOrderHistory(String orderNumber) =>
      _guard(() async {
        final data = await _orderData(orderNumber);
        return _list(data['history'], OrderHistoryModel.fromJson);
      });

  Future<List<InvoiceHistoryModel>> fetchInvoiceHistory(String orderNumber) =>
      _guard(() async {
        final data = await _orderData(orderNumber);
        return _list(data['invoices'], InvoiceHistoryModel.fromJson);
      });

  Future<List<RemarkModel>> fetchRemarks(String orderNumber) => _guard(() async {
        final snapshot = await _orders
            .doc(orderNumber)
            .collection('remarks')
            .orderBy('date')
            .get();
        return snapshot.docs
            .map((doc) => RemarkModel.fromJson(_asJson(doc.data())))
            .toList();
      });

  /// Saves a new remark under the order and returns it for display.
  Future<RemarkModel> addRemark(String orderNumber, String text) => _guard(() async {
        final user = _auth.currentUser;
        if (user == null) {
          throw const AppException('Please log in again to add a remark.');
        }
        final name = user.displayName?.trim() ?? '';
        final author = name.isNotEmpty ? name : (user.email ?? 'Merchant');

        await _orders.doc(orderNumber).collection('remarks').add({
          'remarkedBy': author,
          'remark': text,
          'tags': <String>[],
          'date': FieldValue.serverTimestamp(),
          'readBy': 0,
        });

        return RemarkModel(
          remarkedBy: author,
          remark: text,
          tags: const [],
          date: DateTime.now(),
          readBy: 0,
        );
      });

  // ---------- helpers ----------

  Future<Map<String, dynamic>> _orderData(String orderNumber) async {
    final doc = await _orders.doc(orderNumber).get();
    final data = doc.data();
    if (!doc.exists || data == null) {
      throw const AppException('We could not find what you were looking for.');
    }
    return _asJson(data);
  }

  List<T> _list<T>(dynamic raw, T Function(Map<String, dynamic> json) fromJson) =>
      ((raw as List?) ?? const [])
          .map((e) => fromJson(e as Map<String, dynamic>))
          .toList();

  /// Firestore Timestamps become ISO strings so the existing models can parse them.
  Map<String, dynamic> _asJson(Map<String, dynamic> data) => _plain(data) as Map<String, dynamic>;

  dynamic _plain(dynamic value) {
    if (value is Timestamp) return value.toDate().toIso8601String();
    if (value is Map) {
      return value.map<String, dynamic>((k, v) => MapEntry(k.toString(), _plain(v)));
    }
    if (value is List) return value.map(_plain).toList();
    return value;
  }

  /// Runs a Firestore call with a timeout and turns errors into friendly messages.
  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run().timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const AppException('The server is taking too long to respond. Please try again.');
    } on FirebaseException catch (e) {
      throw AppException(switch (e.code) {
        'permission-denied' => 'You do not have access to this data. Please log in again.',
        'unavailable' => 'No internet connection. Please check your network and try again.',
        'not-found' => 'We could not find what you were looking for.',
        _ => 'Something went wrong. Please try again.',
      });
    }
  }
}