import 'package:flutter/foundation.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/load_state.dart';
import '../model/export_record.dart';
import '../repository/export_history_repository.dart';

/// State of the "Exported Files" list.
class ExportsViewModel extends ChangeNotifier {
  ExportsViewModel(this._repository);

  final ExportHistoryRepository _repository;

  LoadState state = LoadState.loading;
  List<ExportRecord> exports = [];
  String? errorMessage;

  Future<void> load() async {
    state = LoadState.loading;
    notifyListeners();
    try {
      exports = await _repository.fetchMine();
      state = LoadState.success;
    } catch (e) {
      errorMessage = friendlyMessage(
        e,
        fallback: 'Could not load your exported files. Please try again.',
      );
      state = LoadState.error;
    }
    notifyListeners();
  }
}