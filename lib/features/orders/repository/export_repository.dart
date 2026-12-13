import 'dart:async';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/services/excel_service.dart';

/// Backs up exported Excel files to Firestore.
class ExportRepository {
  ExportRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  static const collection = 'order_exports';

  /// A Firestore document holds about 1 MiB, so larger files stay local only.
  static const maxBytes = 900 * 1024;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  Future<void> upload({
    required String fileName,
    required String filter,
    required int rowCount,
    required Uint8List bytes,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AppException('Please log in again to back up the export.');
    }
    if (bytes.length > maxBytes) {
      throw const AppException(
        'The file is too large to back up online. It is saved on your device.',
      );
    }

    try {
      // Firestore queues writes while offline, so a timeout stops the spinner
      // without losing the write.
      await _db.collection(collection).add({
        'userId': user.uid,
        'fileName': fileName,
        'filter': filter,
        'rowCount': rowCount,
        'sizeBytes': bytes.length,
        'mimeType': ExcelService.mimeType,
        'file': Blob(bytes),
        'createdAt': FieldValue.serverTimestamp(),
      }).timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw const AppException(
        'No connection. The file is saved on your device and will upload when you are back online.',
      );
    } on FirebaseException catch (e) {
      throw AppException(switch (e.code) {
        'permission-denied' => 'Not allowed to store exports. Check the Firestore rules.',
        'unavailable' => 'No internet connection. The file is saved on your device.',
        _ => 'Could not back up the file online.',
      });
    }
  }
}