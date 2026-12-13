import 'dart:typed_data';
import 'package:intl/intl.dart';

/// One exported Excel file stored in Firestore.
class ExportRecord {
  const ExportRecord({
    required this.id,
    required this.fileName,
    required this.filter,
    required this.rowCount,
    required this.sizeBytes,
    this.createdAt,
    this.bytes,
  });

  final String id;
  final String fileName;

  /// Which orders were exported, e.g. "All Orders" or "Draft".
  final String filter;
  final int rowCount;
  final int sizeBytes;

  /// Null while the server timestamp of a just-created export is still pending.
  final DateTime? createdAt;

  /// The .xlsx file itself.
  final Uint8List? bytes;

  /// e.g. "512 B", "5.1 KB", "1.2 MB"
  String get sizeLabel {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  /// e.g. "13/12/2026 17:10"
  String get createdLabel => createdAt == null
      ? 'Just now'
      : DateFormat('dd/MM/yyyy HH:mm').format(createdAt!);
}