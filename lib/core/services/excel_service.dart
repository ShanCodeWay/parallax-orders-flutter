import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';

/// Builds an .xlsx file from a table of strings and saves it on the device.
class ExcelService {
  Future<String> saveTable({
    required List<String> headers,
    required List<List<String>> rows,
    required String fileName,
  }) async {
    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null) excel.rename(defaultSheet, 'Orders');
    final sheet = excel['Orders'];

    sheet.appendRow(headers.map((h) => TextCellValue(h)).toList());
    for (final row in rows) {
      sheet.appendRow(row.map((c) => TextCellValue(c)).toList());
    }

    final bytes = excel.save();
    if (bytes == null) throw Exception('Could not build the Excel file');

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName.xlsx');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }
}