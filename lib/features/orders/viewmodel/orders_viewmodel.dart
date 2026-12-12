import 'package:flutter/foundation.dart';
import '../../../core/services/excel_service.dart';
import '../../../core/utils/load_state.dart';
import '../model/order_model.dart';
import '../repository/orders_repository.dart';

class OrdersViewModel extends ChangeNotifier {
  OrdersViewModel(this._repository, this._excelService, {this.status});

  final OrdersRepository _repository;
  final ExcelService _excelService;
  final String? status; // null = all orders

  LoadState state = LoadState.loading;
  List<OrderModel> orders = [];
  String? errorMessage;
  bool isDownloading = false;

  Future<void> load() async {
    state = LoadState.loading;
    notifyListeners();
    try {
      orders = await _repository.fetchOrders(status: status);
      state = LoadState.success;
    } catch (_) {
      errorMessage = 'Could not load orders. Please try again.';
      state = LoadState.error;
    }
    notifyListeners();
  }

  /// Saves the current list as an Excel file. Returns the file path, or null on failure.
  Future<String?> downloadExcel() async {
    isDownloading = true;
    notifyListeners();
    try {
      final name = (status ?? 'all_orders').toLowerCase().replaceAll(' ', '_');
      return await _excelService.saveTable(
        headers: const ['Order Number', 'Status'],
        rows: orders.map((o) => [o.orderNumber, o.status]).toList(),
        fileName: 'orders_$name',
      );
    } catch (_) {
      return null;
    } finally {
      isDownloading = false;
      notifyListeners();
    }
  }
}