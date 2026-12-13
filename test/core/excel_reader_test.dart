import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_orders/core/errors/app_exception.dart';
import 'package:parallax_orders/core/services/excel_reader.dart';
import 'package:parallax_orders/core/services/excel_service.dart';

void main() {
  test('reads back exactly what ExcelService wrote', () {
    final bytes = ExcelService().buildTable(
      sheetName: 'Orders',
      headers: const ['#', 'Order Number', 'Status'],
      rows: const [
        ['1', 'CFC0060300', 'Confirmed'],
        ['2', 'CFC0060301', 'Cancelled'],
      ],
    );

    final sheets = ExcelReader().read(bytes);

    expect(sheets, hasLength(1));
    expect(sheets.first.name, 'Orders');
    expect(sheets.first.headers, ['#', 'Order Number', 'Status']);
    expect(sheets.first.rows, [
      ['1', 'CFC0060300', 'Confirmed'],
      ['2', 'CFC0060301', 'Cancelled'],
    ]);
    expect(sheets.first.columnCount, 3);
  });

  test('bytes that are not an Excel file give a friendly error', () {
    expect(
      () => ExcelReader().read(Uint8List.fromList([1, 2, 3, 4])),
      throwsA(
        isA<AppException>().having(
          (e) => e.message,
          'message',
          'This file could not be read. It may be damaged.',
        ),
      ),
    );
  });
}