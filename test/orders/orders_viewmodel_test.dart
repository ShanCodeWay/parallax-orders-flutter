import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax_orders/core/errors/app_exception.dart';
import 'package:parallax_orders/core/services/excel_service.dart';
import 'package:parallax_orders/core/utils/load_state.dart';
import 'package:parallax_orders/features/orders/model/order_model.dart';
import 'package:parallax_orders/features/orders/repository/export_repository.dart';
import 'package:parallax_orders/features/orders/repository/orders_repository.dart';
import 'package:parallax_orders/features/orders/viewmodel/orders_viewmodel.dart';

class MockOrdersRepository extends Mock implements OrdersRepository {}

/// Records what the view model asks the Excel service to do.
class FakeExcelService implements ExcelService {
  bool failBuild = false;
  List<String>? lastHeaders;
  List<List<String>>? lastRows;
  final savedNames = <String>[];
  String? sharedPath;

  @override
  Uint8List buildTable({
    required String sheetName,
    required List<String> headers,
    required List<List<String>> rows,
  }) {
    if (failBuild) throw const AppException('Could not build the Excel file.');
    lastHeaders = headers;
    lastRows = rows;
    return Uint8List.fromList([1, 2, 3]);
  }

  @override
  Future<String> saveToDevice(Uint8List bytes, String fileName) async {
    savedNames.add(fileName);
    return '/tmp/$fileName';
  }

  @override
  Future<void> shareFile(String path) async => sharedPath = path;
}

class FakeExportRepository implements ExportRepository {
  bool fail = false;
  int uploads = 0;
  String? lastFilter;
  int? lastRowCount;

  @override
  Future<void> upload({
    required String fileName,
    required String filter,
    required int rowCount,
    required Uint8List bytes,
  }) async {
    if (fail) {
      throw const AppException('No internet connection. The file is saved on your device.');
    }
    uploads++;
    lastFilter = filter;
    lastRowCount = rowCount;
  }
}

const orders = [
  OrderModel(orderNumber: 'CFC0060300', status: 'Confirmed'),
  OrderModel(orderNumber: 'CFC0060301', status: 'Draft'),
];

void main() {
  late MockOrdersRepository repo;
  late FakeExcelService excel;
  late FakeExportRepository export;
  late OrdersViewModel vm;

  setUp(() {
    repo = MockOrdersRepository();
    excel = FakeExcelService();
    export = FakeExportRepository();
    vm = OrdersViewModel(repo, excel, export);
  });

  group('load', () {
    test('loads all orders when there is no status filter', () async {
      when(() => repo.fetchOrders(status: null)).thenAnswer((_) async => orders);

      await vm.load();

      expect(vm.state, LoadState.success);
      expect(vm.orders, orders);
    });

    test('passes the status filter to the repository', () async {
      when(() => repo.fetchOrders(status: 'Draft'))
          .thenAnswer((_) async => [orders[1]]);
      final draftVm = OrdersViewModel(repo, excel, export, status: 'Draft');

      await draftVm.load();

      expect(draftVm.orders, [orders[1]]);
    });

    test('a failed load shows the friendly message', () async {
      when(() => repo.fetchOrders(status: null))
          .thenThrow(const AppException('No internet connection.'));

      await vm.load();

      expect(vm.state, LoadState.error);
      expect(vm.errorMessage, 'No internet connection.');
    });
  });

  group('downloadExcel', () {
    setUp(() async {
      when(() => repo.fetchOrders(status: null)).thenAnswer((_) async => orders);
      await vm.load();
    });

    test('builds the sheet, saves it and backs it up', () async {
      final result = await vm.downloadExcel();

      expect(result, isNotNull);
      expect(result!.uploaded, isTrue);
      expect(result.fileName, startsWith('orders_all_orders_'));
      expect(result.fileName, endsWith('.xlsx'));
      expect(excel.lastHeaders, ['#', 'Order Number', 'Status']);
      expect(excel.lastRows, [
        ['1', 'CFC0060300', 'Confirmed'],
        ['2', 'CFC0060301', 'Draft'],
      ]);
      expect(excel.savedNames, hasLength(1));
      expect(export.uploads, 1);
      expect(export.lastFilter, 'All Orders');
      expect(export.lastRowCount, 2);
      expect(vm.isDownloading, isFalse);
    });

    test('a failed upload keeps the local file and reports why', () async {
      export.fail = true;

      final result = await vm.downloadExcel();

      expect(result, isNotNull);
      expect(result!.uploaded, isFalse);
      expect(result.uploadNote, contains('saved on your device'));
      expect(excel.savedNames, hasLength(1));
    });

    test('a failure while building the file returns null with an error', () async {
      excel.failBuild = true;

      final result = await vm.downloadExcel();

      expect(result, isNull);
      expect(vm.exportError, 'Could not build the Excel file.');
      expect(excel.savedNames, isEmpty);
      expect(vm.isDownloading, isFalse);
    });

    test('shareExport shares the saved file', () async {
      final result = await vm.downloadExcel();

      await vm.shareExport(result!);

      expect(excel.sharedPath, result.filePath);
    });
  });

  test('downloading with no orders does nothing', () async {
    when(() => repo.fetchOrders(status: null)).thenAnswer((_) async => const []);
    await vm.load();

    final result = await vm.downloadExcel();

    expect(result, isNull);
    expect(excel.savedNames, isEmpty);
  });
}