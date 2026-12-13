import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_orders/core/utils/number_formatter.dart';

void main() {
  test('formatCompact shortens large numbers for the dashboard cards', () {
    expect(formatCompact(0), '0');
    expect(formatCompact(999), '999');
    expect(formatCompact(1000), '1k');
    expect(formatCompact(3100), '3.1k');
    expect(formatCompact(234100), '234.1k');
    expect(formatCompact(678700), '678.7k');
    expect(formatCompact(1200000), '1.2M');
    expect(formatCompact(2000000), '2M');
  });
}