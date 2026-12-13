import 'dart:io';
import 'dart:typed_data';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../errors/app_exception.dart';
import 'package:share_plus/share_plus.dart';
/// Builds, saves and shares .xlsx files.
class ExcelService {
  static const mimeType =
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

  /// Builds an .xlsx file in memory with a bold header row.
  Uint8List buildTable({
    required String sheetName,
    required List<String> headers,
    required List<List<String>> rows,
  }) {
    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null) excel.rename(defaultSheet, sheetName);
    final sheet = excel[sheetName];

    final headerStyle = CellStyle(bold: true);
    for (var c = 0; c < headers.length; c++) {
      final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: 0));
      cell.value = TextCellValue(headers[c]);
      cell.cellStyle = headerStyle;
      sheet.setColumnWidth(c, 24);
    }
    for (final row in rows) {
      sheet.appendRow(row.map((value) => TextCellValue(value)).toList());
    }

    final saved = excel.save();
    if (saved == null) {
      throw const AppException('Could not build the Excel file.');
    }
    return Uint8List.fromList(saved);
  }

  /// Saves the file in the app's documents folder and returns its path.
  Future<String> saveToDevice(Uint8List bytes, String fileName) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  /// Opens the system share sheet so the user can open, send or save the file.
Future<void> shareFile(String path) async {
  await Share.shareXFiles(
    [XFile(path)],
    text: 'Orders Report',
  );
}
}