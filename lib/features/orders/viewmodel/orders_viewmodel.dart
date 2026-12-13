import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/services/excel_service.dart';
import '../../../core/utils/load_state.dart';
import '../model/export_result.dart';
import '../model/order_model.dart';
import '../repository/export_repository.dart';
import '../repository/orders_repository.dart';

class OrdersViewModel extends ChangeNotifier {
  OrdersViewModel(
    this._repository,
    this._excelService,
    this._exportRepository, {
    this.status,
  });

  final OrdersRepository _repository;
  final ExcelService _excelService;
  final ExportRepository _exportRepository;
  final String? status; // null = all orders

  LoadState state = LoadState.loading;
  List<OrderModel> orders = [];
  String? errorMessage;

  bool isDownloading = false;
  String? exportError;

  Future<void> load() async {
    state = LoadState.loading;
    notifyListeners();
    try {
      orders = await _repository.fetchOrders(status: status);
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

  /// Builds the Excel file, saves it on the device, then backs it up to
  /// Firestore. Returns null if the file itself could not be created.
  /// A failed upload does not fail the export: the local file is kept.
  Future<ExportResult?> downloadExcel() async {
    if (orders.isEmpty || isDownloading) return null;

    isDownloading = true;
    exportError = null;
    notifyListeners();
    try {
      final label = status ?? 'All Orders';
      final stamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
      final fileName =
          'orders_${label.toLowerCase().replaceAll(' ', '_')}_$stamp.xlsx';

      final bytes = _excelService.buildTable(
        sheetName: 'Orders',
        headers: const ['#', 'Order Number', 'Status'],
        rows: [
          for (var i = 0; i < orders.length; i++)
            ['${i + 1}', orders[i].orderNumber, orders[i].status],
        ],
      );
      final path = await _excelService.saveToDevice(bytes, fileName);

      var uploaded = false;
      String? note;
      try {
        await _exportRepository.upload(
          fileName: fileName,
          filter: label,
          rowCount: orders.length,
          bytes: bytes,
        );
        uploaded = true;
      } catch (e) {
        note = friendlyMessage(e, fallback: 'Could not back up the file online.');
      }

      return ExportResult(
        filePath: path,
        fileName: fileName,
        uploaded: uploaded,
        uploadNote: note,
      );
    } catch (e) {
      exportError = friendlyMessage(
        e,
        fallback: 'Could not create the Excel file. Please try again.',
      );
      return null;
    } finally {
      isDownloading = false;
      notifyListeners();
    }
  }

  Future<void> shareExport(ExportResult result) =>
      _excelService.shareFile(result.filePath);
}