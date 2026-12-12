/// 3100 -> "3.1k", 678700 -> "678.7k", 1200000 -> "1.2M"
String formatCompact(num value) {
  if (value >= 1000000) return '${_trim(value / 1000000)}M';
  if (value >= 1000) return '${_trim(value / 1000)}k';
  return value.toStringAsFixed(0);
}

String _trim(double v) {
  final s = v.toStringAsFixed(1);
  return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
}