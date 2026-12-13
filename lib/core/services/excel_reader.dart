import 'dart:typed_data';
import 'package:excel/excel.dart';
import '../errors/app_exception.dart';

/// One sheet of a workbook, ready to show as a table.
class ExcelSheetData {
  const ExcelSheetData({
    required this.name,
    required this.headers,
    required this.rows,
  });

  final String name;

  /// First row of the sheet.
  final List<String> headers;

  /// Every row after the header. Each row has exactly [columnCount] cells.
  final List<List<String>> rows;

  int get columnCount => headers.length;
}

/// Reads .xlsx files into plain text tables.
class ExcelReader {
  /// Returns every sheet of the workbook.
  /// Throws an [AppException] with a friendly message if the bytes are not a valid .xlsx file.
  List<ExcelSheetData> read(Uint8List bytes) {
    try {
      final workbook = Excel.decodeBytes(bytes);
      final sheets = <ExcelSheetData>[];

      for (final entry in workbook.tables.entries) {
        final grid = entry.value.rows
            .map((row) => row.map(_cellText).toList())
            .toList();

        if (grid.isEmpty) {
          sheets.add(ExcelSheetData(name: entry.key, headers: const [], rows: const []));
          continue;
        }

        // Make every row as wide as the widest one.
        final columns = grid.fold<int>(
          0,
          (widest, row) => row.length > widest ? row.length : widest,
        );
        List<String> pad(List<String> row) =>
            [...row, ...List.filled(columns - row.length, '')];

        sheets.add(ExcelSheetData(
          name: entry.key,
          headers: pad(grid.first),
          rows: [for (final row in grid.skip(1)) pad(row)],
        ));
      }
      return sheets;
    } catch (_) {
      throw const AppException('This file could not be read. It may be damaged.');
    }
  }

  String _cellText(Data? cell) {
    final value = cell?.value;
    return switch (value) {
      null => '',
      TextCellValue() => _plain(value.value),
      FormulaCellValue() => value.formula,
      _ => value.toString(),
    };
  }

  /// Text cells hold a String in some versions and a rich-text object in others.
  String _plain(Object text) => text is String ? text : text.toString();
}