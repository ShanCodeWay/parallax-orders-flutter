import 'package:flutter/foundation.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/services/excel_reader.dart';
import '../../../core/services/excel_service.dart';
import '../../../core/utils/load_state.dart';
import '../model/export_record.dart';

/// Reads one exported file and shows its sheets.
class ExportViewerViewModel extends ChangeNotifier {
  ExportViewerViewModel(this.record, this._reader, this._excel);

  final ExportRecord record;
  final ExcelReader _reader;
  final ExcelService _excel;

  LoadState state = LoadState.loading;
  String? errorMessage;
  List<ExcelSheetData> sheets = [];
  int selectedSheet = 0;
  bool isSharing = false;

  ExcelSheetData get sheet => sheets[selectedSheet];

  /// Parses the file. Everything is in memory, so this is quick.
  void load() {
    try {
      final bytes = record.bytes;
      if (bytes == null || bytes.isEmpty) {
        throw const AppException('This export has no file data.');
      }
      final parsed = _reader.read(bytes);
      if (parsed.isEmpty) {
        throw const AppException('This file has no sheets.');
      }
      sheets = parsed;
      selectedSheet = 0;
      state = LoadState.success;
    } catch (e) {
      errorMessage = friendlyMessage(
        e,
        fallback: 'This file could not be read. It may be damaged.',
      );
      state = LoadState.error;
    }
    notifyListeners();
  }

  void selectSheet(int index) {
    selectedSheet = index;
    notifyListeners();
  }

  /// Saves the file on the device and opens the share sheet.
  /// Returns an error message to show, or null on success.
  Future<String?> share() async {
    final bytes = record.bytes;
    if (bytes == null || isSharing) return null;

    isSharing = true;
    notifyListeners();
    try {
      final path = await _excel.saveToDevice(bytes, record.fileName);
      await _excel.shareFile(path);
      return null;
    } catch (e) {
      return friendlyMessage(e, fallback: 'Could not share the file. Please try again.');
    } finally {
      isSharing = false;
      notifyListeners();
    }
  }
}