import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/firestore_json.dart';
import '../model/tracking_model.dart';

/// Reads live tracking data from the order document in Firestore.
class TrackingRepository {
  TrackingRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  /// Emits a new [TrackingModel] every time the order changes
  /// (new position, new status). Errors arrive as [AppException]s.
  Stream<TrackingModel> watch(String orderNumber) => _db
      .collection('orders')
      .doc(orderNumber)
      .snapshots()
      .map(_parse)
      .transform(
        StreamTransformer<TrackingModel, TrackingModel>.fromHandlers(
          handleError: (error, stackTrace, sink) =>
              sink.addError(_friendly(error), stackTrace),
        ),
      );

  TrackingModel _parse(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (!doc.exists || data == null) {
      throw const AppException('We could not find that order.');
    }
    return TrackingModel.fromOrderJson(firestoreToJson(data));
  }

  Object _friendly(Object error) {
    if (error is AppException) return error;
    if (error is FirebaseException) {
      return AppException(switch (error.code) {
        'permission-denied' => 'You do not have access to this order. Please log in again.',
        'unavailable' => 'No internet connection. Please check your network and try again.',
        _ => 'Could not load tracking details. Please try again.',
      });
    }
    return const AppException('Could not load tracking details. Please try again.');
  }
}