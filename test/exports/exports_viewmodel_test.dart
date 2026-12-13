import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax_orders/core/errors/app_exception.dart';
import 'package:parallax_orders/core/utils/load_state.dart';
import 'package:parallax_orders/features/exports/model/export_record.dart';
import 'package:parallax_orders/features/exports/repository/export_history_repository.dart';
import 'package:parallax_orders/features/exports/viewmodel/exports_viewmodel.dart';

class MockExportHistoryRepository extends Mock implements ExportHistoryRepository {}

const sample = ExportRecord(
  id: '1',
  fileName: 'orders_all_orders_20261213_1710.xlsx',
  filter: 'All Orders',
  rowCount: 14,
  sizeBytes: 5227,
);

void main() {
  late MockExportHistoryRepository repo;
  late ExportsViewModel vm;

  setUp(() {
    repo = MockExportHistoryRepository();
    vm = ExportsViewModel(repo);
  });

  test('loads the exported files', () async {
    when(() => repo.fetchMine()).thenAnswer((_) async => [sample]);

    await vm.load();

    expect(vm.state, LoadState.success);
    expect(vm.exports, [sample]);
  });

  test('no exports is a normal, empty success', () async {
    when(() => repo.fetchMine()).thenAnswer((_) async => const []);

    await vm.load();

    expect(vm.state, LoadState.success);
    expect(vm.exports, isEmpty);
  });

  test('a friendly error is shown as is', () async {
    when(() => repo.fetchMine())
        .thenThrow(const AppException('No internet connection.'));

    await vm.load();

    expect(vm.state, LoadState.error);
    expect(vm.errorMessage, 'No internet connection.');
  });

  test('an unexpected error uses the fallback message', () async {
    when(() => repo.fetchMine()).thenThrow(Exception('boom'));

    await vm.load();

    expect(vm.errorMessage, 'Could not load your exported files. Please try again.');
  });
}