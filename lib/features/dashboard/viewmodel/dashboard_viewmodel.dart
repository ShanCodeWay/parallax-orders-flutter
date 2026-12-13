import 'package:flutter/foundation.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/load_state.dart';
import '../model/stats_model.dart';
import '../repository/dashboard_repository.dart';

/// State of the dashboard screen.
class DashboardViewModel extends ChangeNotifier {
  DashboardViewModel(this._repository);

  final DashboardRepository _repository;

  LoadState state = LoadState.loading;
  StatsModel? stats;
  String? errorMessage;

  Future<void> load() async {
    state = LoadState.loading;
    notifyListeners();
    try {
      stats = await _repository.fetchStats();
      state = LoadState.success;
    } catch (e) {
      errorMessage = friendlyMessage(
        e,
        fallback: 'Could not load the dashboard. Please try again.',
      );
      state = LoadState.error;
    }
    notifyListeners();
  }
}