import 'package:flutter/foundation.dart';
import '../../../core/utils/load_state.dart';
import '../model/invoice_history_model.dart';
import '../model/order_details_model.dart';
import '../model/order_history_model.dart';
import '../model/remark_model.dart';
import '../repository/orders_repository.dart';

class OrderDetailsViewModel extends ChangeNotifier {
  /// [initialTab] null opens the "View Order Details" page first;
  /// a number opens the tabs page on that tab (0 history, 1 invoice, 2 remarks).
  OrderDetailsViewModel(this._repository, this.orderNumber, {int? initialTab})
      : showTabs = initialTab != null,
        selectedTab = initialTab ?? 0;

  static const tabs = ['Order History', 'Invoice History', 'General Remark'];
  static const remarksTab = 2;

  final OrdersRepository _repository;
  final String orderNumber;

  LoadState state = LoadState.loading;
  String? errorMessage;

  bool showTabs;
  int selectedTab;
  bool isSaving = false;

  OrderDetailsModel? details;
  List<OrderHistoryModel> orderHistory = [];
  List<InvoiceHistoryModel> invoiceHistory = [];
  List<RemarkModel> remarks = [];

  Future<void> load() async {
    state = LoadState.loading;
    notifyListeners();
    try {
      final results = await (
        _repository.fetchOrderDetails(orderNumber),
        _repository.fetchOrderHistory(orderNumber),
        _repository.fetchInvoiceHistory(orderNumber),
        _repository.fetchRemarks(orderNumber),
      ).wait;
      details = results.$1;
      orderHistory = results.$2;
      invoiceHistory = results.$3;
      remarks = results.$4;
      state = LoadState.success;
    } catch (_) {
      errorMessage = 'Could not load order details. Please try again.';
      state = LoadState.error;
    }
    notifyListeners();
  }

  void openTabs() {
    showTabs = true;
    notifyListeners();
  }

  void backToDetails() {
    showTabs = false;
    notifyListeners();
  }

  void selectTab(int index) {
    selectedTab = index;
    notifyListeners();
  }

  /// Adds a remark. Returns true on success.
  Future<bool> addRemark(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return false;
    isSaving = true;
    notifyListeners();
    try {
      final remark = await _repository.addRemark(orderNumber, trimmed);
      remarks = [...remarks, remark];
      return true;
    } catch (_) {
      return false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }
}