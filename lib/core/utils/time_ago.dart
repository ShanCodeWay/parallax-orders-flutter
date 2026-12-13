import 'package:intl/intl.dart';

/// "Just now", "5 min ago", "3 h ago", "2 d ago", or the date for older times.
/// [now] is only for tests.
String timeAgo(DateTime? time, {DateTime? now}) {
  if (time == null) return 'Just now';
  final difference = (now ?? DateTime.now()).difference(time);

  if (difference.isNegative || difference.inSeconds < 60) return 'Just now';
  if (difference.inMinutes < 60) return '${difference.inMinutes} min ago';
  if (difference.inHours < 24) return '${difference.inHours} h ago';
  if (difference.inDays < 7) return '${difference.inDays} d ago';
  return DateFormat('dd/MM/yyyy').format(time);
}