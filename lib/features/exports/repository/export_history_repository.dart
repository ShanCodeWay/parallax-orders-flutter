import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../../core/errors/app_exception.dart';
import '../../orders/repository/export_repository.dart';
import '../model/export_record.dart';

/// Reads the Excel files the logged-in user has exported.
class ExportHistoryRepository {
  ExportHistoryRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  /// The user's exports, newest first.
  /// The query filters by owner, as the Firestore rules require.
  /// Sorting happens here so no composite index is needed.
  Future<List<ExportRecord>> fetchMine() async {
    final user = _requireUser();
    try {
      final snapshot = await _db
          .collection(ExportRepository.collection)
          .where('userId', isEqualTo: user.uid)
          .get()
          .timeout(const Duration(seconds: 20));

      final records = snapshot.docs.map((doc) => _toRecord(doc.id, doc.data())).toList();

      // A missing timestamp means the export was just created: show it first.
      final now = DateTime.now();
      records.sort((a, b) => (b.createdAt ?? now).compareTo(a.createdAt ?? now));
      return records;
    } on TimeoutException {
      throw const AppException('The server is taking too long to respond. Please try again.');
    } on FirebaseException catch (e) {
      throw _mapError(e);
    }
  }

  /// One export by id (used when a notification about it is tapped).
  Future<ExportRecord> fetchById(String id) async {
    _requireUser();
    try {
      final doc = await _db
          .collection(ExportRepository.collection)
          .doc(id)
          .get()
          .timeout(const Duration(seconds: 20));
      final data = doc.data();
      if (!doc.exists || data == null) {
        throw const AppException('That exported file no longer exists.');
      }
      return _toRecord(doc.id, data);
    } on TimeoutException {
      throw const AppException('The server is taking too long to respond. Please try again.');
    } on FirebaseException catch (e) {
      throw _mapError(e);
    }
  }

  User _requireUser() {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AppException('Please log in again to see your exported files.');
    }
    return user;
  }

  AppException _mapError(FirebaseException e) => AppException(switch (e.code) {
        'permission-denied' => 'You do not have access to these files. Please log in again.',
        'unavailable' => 'No internet connection. Please check your network and try again.',
        _ => 'Something went wrong. Please try again.',
      });

  ExportRecord _toRecord(String id, Map<String, dynamic> data) {
    final file = data['file'];
    return ExportRecord(
      id: id,
      fileName: data['fileName'] as String? ?? 'export.xlsx',
      filter: data['filter'] as String? ?? 'All Orders',
      rowCount: (data['rowCount'] as num?)?.toInt() ?? 0,
      sizeBytes: (data['sizeBytes'] as num?)?.toInt() ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      bytes: file is Blob ? file.bytes : null,
    );
  }
}