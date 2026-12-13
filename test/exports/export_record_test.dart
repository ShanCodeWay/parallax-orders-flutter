import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_orders/features/exports/model/export_record.dart';

ExportRecord record({int size = 5227, DateTime? createdAt}) => ExportRecord(
      id: 'abc',
      fileName: 'orders_all_orders_20261213_1710.xlsx',
      filter: 'All Orders',
      rowCount: 14,
      sizeBytes: size,
      createdAt: createdAt,
    );

void main() {
  test('sizeLabel uses B, KB and MB', () {
    expect(record(size: 512).sizeLabel, '512 B');
    expect(record(size: 5227).sizeLabel, '5.1 KB');
    expect(record(size: 2 * 1024 * 1024).sizeLabel, '2.0 MB');
  });

  test('createdLabel formats the date, or says "Just now" while pending', () {
    expect(record(createdAt: DateTime(2026, 12, 13, 17, 10)).createdLabel, '13/12/2026 17:10');
    expect(record().createdLabel, 'Just now');
  });
}