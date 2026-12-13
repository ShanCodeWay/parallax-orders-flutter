import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_orders/core/utils/time_ago.dart';

void main() {
  final now = DateTime(2026, 12, 13, 18, 0);

  test('recent and missing times say "Just now"', () {
    expect(timeAgo(null, now: now), 'Just now');
    expect(timeAgo(now.subtract(const Duration(seconds: 20)), now: now), 'Just now');
    expect(timeAgo(now.add(const Duration(minutes: 5)), now: now), 'Just now');
  });

  test('minutes, hours and days', () {
    expect(timeAgo(now.subtract(const Duration(minutes: 5)), now: now), '5 min ago');
    expect(timeAgo(now.subtract(const Duration(hours: 3)), now: now), '3 h ago');
    expect(timeAgo(now.subtract(const Duration(days: 2)), now: now), '2 d ago');
  });

  test('a week or more shows the date', () {
    expect(timeAgo(DateTime(2026, 12, 1, 9, 0), now: now), '01/12/2026');
  });
}