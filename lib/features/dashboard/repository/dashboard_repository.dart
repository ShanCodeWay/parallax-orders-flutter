import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../model/stats_model.dart';

class DashboardRepository {
  DashboardRepository({ApiClient? api}) : _api = api ?? ApiClient.shared;

  final ApiClient _api;

  Future<StatsModel> fetchStats() =>
      _api.getObject(ApiConstants.stats, StatsModel.fromJson);
}