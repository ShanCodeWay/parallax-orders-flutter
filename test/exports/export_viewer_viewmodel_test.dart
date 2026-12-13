import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_orders/core/services/excel_reader.dart';
import 'package:parallax_orders/core/services/excel_service.dart';
import 'package:parallax_orders/core/utils/load_state.dart';
import 'package:parallax_orders/features/exports/model/export_record.dart';
import 'package:parallax_orders/features/exports/viewmodel/export_viewer_viewmodel.dart';

ExportRecord recordWith(Uint8List? bytes) => ExportRecord(
      id: '1',
      fileName: 'orders.xlsx',
      filter: 'All Orders',
      rowCount: 2,
      sizeBytes: bytes?.length ?? 0,
      bytes: bytes,
    );

ExportViewerViewModel viewModelFor(Uint8List? bytes) =>
    ExportViewerViewModel(recordWith(bytes), ExcelReader(), ExcelService());

void main() {
  final workbook = ExcelService().buildTable(
    sheetName: 'Orders',
    headers: const ['#', 'Order Number', 'Status'],
    rows: const [
      ['1', 'CFC0060300', 'Confirmed'],
      ['2', 'CFC0060301', 'Cancelled'],
    ],
  );

  test('opens a valid file and exposes its first sheet', () {
    final vm = viewModelFor(workbook)..load();

    expect(vm.state, LoadState.success);
    expect(vm.sheets, hasLength(1));
    expect(vm.sheet.name, 'Orders');
    expect(vm.sheet.rows, hasLength(2));
  });

  test('a record without file data shows an error', () {
    final vm = viewModelFor(null)..load();

    expect(vm.state, LoadState.error);
    expect(vm.errorMessage, 'This export has no file data.');
  });

  test('a damaged file shows a friendly error', () {
    final vm = viewModelFor(Uint8List.fromList([9, 9, 9, 9]))..load();

    expect(vm.state, LoadState.error);
    expect(vm.errorMessage, 'This file could not be read. It may be damaged.');
  });

  test('selectSheet keeps the chosen sheet and notifies listeners', () {
    final vm = viewModelFor(workbook)..load();
    var notified = 0;
    vm.addListener(() => notified++);

    vm.selectSheet(0);

    expect(vm.selectedSheet, 0);
    expect(notified, 1);
  });
}