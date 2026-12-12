import 'package:flutter/foundation.dart';
import '../../../core/utils/load_state.dart';
import '../model/order_status_count.dart';
import '../repository/orders_repository.dart';

class MyOrdersViewModel extends ChangeNotifier {
  MyOrdersViewModel(this._repository);

  final OrdersRepository _repository;

  LoadState state = LoadState.loading;
  List<OrderStatusCount> counts = [];
  String? errorMessage;

  Future<void> load() async {
    state = LoadState.loading;
    notifyListeners();
    try {
      counts = await _repository.fetchStatusCounts();
      state = LoadState.success;
    } catch (_) {
      errorMessage = 'Could not load orders. Please try again.';
      state = LoadState.error;
    }
    notifyListeners();
  }
}