/// Outcome of one Excel export.
class ExportResult {
  const ExportResult({
    required this.filePath,
    required this.fileName,
    required this.uploaded,
    this.uploadNote,
  });

  final String filePath;
  final String fileName;

  /// True when the file was also backed up to Firestore.
  final bool uploaded;

  /// Why the upload did not happen (shown to the user), if it did not.
  final String? uploadNote;
}