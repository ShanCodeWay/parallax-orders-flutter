import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../model/status_stat_model.dart';

class StatusRepository {
  StatusRepository({ApiClient? api}) : _api = api ?? ApiClient.shared;

  final ApiClient _api;

  Future<List<StatusStatModel>> fetchStatuses() =>
      _api.getList(ApiConstants.statusStats, StatusStatModel.fromJson);
}