import 'package:flutter/foundation.dart';
import '../../../core/utils/load_state.dart';
import '../model/status_stat_model.dart';
import '../repository/status_repository.dart';

class StatusStatisticsViewModel extends ChangeNotifier {
  StatusStatisticsViewModel(this._repository);

  static const _initialCount = 6;
  final StatusRepository _repository;

  LoadState state = LoadState.loading;
  List<StatusStatModel> statuses = [];
  String? errorMessage;

  int? expandedIndex = 0; // first card open, like the design
  bool _showAll = false;

  List<StatusStatModel> get visible =>
      _showAll ? statuses : statuses.take(_initialCount).toList();
  bool get hasMore => !_showAll && statuses.length > _initialCount;

  Future<void> load() async {
    state = LoadState.loading;
    notifyListeners();
    try {
      statuses = await _repository.fetchStatuses();
      state = LoadState.success;
    } catch (_) {
      errorMessage = 'Could not load status statistics. Please try again.';
      state = LoadState.error;
    }
    notifyListeners();
  }

  /// Only one tile is expanded at a time.
  void toggle(int index) {
    expandedIndex = expandedIndex == index ? null : index;
    notifyListeners();
  }

  void showMore() {
    _showAll = true;
    notifyListeners();
  }
}