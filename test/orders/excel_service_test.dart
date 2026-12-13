import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_orders/core/services/excel_service.dart';

void main() {
  test('buildTable creates a valid .xlsx with a header and data rows', () {
    final bytes = ExcelService().buildTable(
      sheetName: 'Orders',
      headers: const ['#', 'Order Number', 'Status'],
      rows: const [
        ['1', 'CFC0060300', 'Confirmed'],
        ['2', 'CFC0060301', 'Cancelled'],
      ],
    );

    // .xlsx files are zip archives, which start with "PK".
    expect(bytes.sublist(0, 2), [0x50, 0x4B]);

    final decoded = Excel.decodeBytes(bytes);
    expect(decoded.tables.keys, contains('Orders'));
    final sheet = decoded['Orders'];
    expect(sheet.maxRows, 3); // header + 2 orders
    expect(sheet.maxColumns, 3);
  });
}