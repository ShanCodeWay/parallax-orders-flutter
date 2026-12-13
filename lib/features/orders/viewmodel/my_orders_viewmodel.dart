import 'package:flutter/foundation.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/load_state.dart';
import '../model/order_status_count.dart';
import '../repository/orders_repository.dart';

/// State of the My Orders status grid.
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
    } catch (e) {
      errorMessage = friendlyMessage(
        e,
        fallback: 'Could not load orders. Please try again.',
      );
      state = LoadState.error;
    }
    notifyListeners();
  }
}