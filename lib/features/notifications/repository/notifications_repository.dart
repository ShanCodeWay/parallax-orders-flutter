import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/firestore_json.dart';
import '../model/app_notification.dart';

/// Reads notifications live and marks them as read.
class NotificationsRepository {
  NotificationsRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('notifications');

  /// The user's personal notifications plus the shared ones, newest first.
  /// Two simple queries are merged here, which needs no Firestore index.
  Stream<List<AppNotification>> watch(String uid) {
    late final StreamController<List<AppNotification>> controller;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? mineSub;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? sharedSub;
    var mine = <AppNotification>[];
    var shared = <AppNotification>[];
    var mineReady = false;
    var sharedReady = false;

    void emit() {
      // Wait for both queries so the unread count does not flicker.
      if (!mineReady || !sharedReady) return;
      final now = DateTime.now();
      final all = [...mine, ...shared]
        ..sort((a, b) => (b.createdAt ?? now).compareTo(a.createdAt ?? now));
      controller.add(all.take(100).toList());
    }

    void fail(Object error, StackTrace stackTrace) =>
        controller.addError(_friendly(error), stackTrace);

    controller = StreamController<List<AppNotification>>(
      onListen: () {
        mineSub = _col.where('userId', isEqualTo: uid).snapshots().listen((snapshot) {
          mine = _parse(snapshot);
          mineReady = true;
          emit();
        }, onError: fail);
        sharedSub = _col.where('userId', isNull: true).snapshots().listen((snapshot) {
          shared = _parse(snapshot);
          sharedReady = true;
          emit();
        }, onError: fail);
      },
      onCancel: () async {
        await mineSub?.cancel();
        await sharedSub?.cancel();
      },
    );
    return controller.stream;
  }

  Future<void> markRead(AppNotification notification, String uid) => _guard(() {
        final ref = _col.doc(notification.id);
        return notification.isShared
            ? ref.update({'readBy': FieldValue.arrayUnion([uid])})
            : ref.update({'isRead': true});
      });

  Future<void> markAllRead(List<AppNotification> notifications, String uid) =>
      _guard(() async {
        // A batch holds at most 500 writes.
        for (var start = 0; start < notifications.length; start += 400) {
          final batch = _db.batch();
          for (final n in notifications.skip(start).take(400)) {
            batch.update(
              _col.doc(n.id),
              n.isShared
                  ? {'readBy': FieldValue.arrayUnion([uid])}
                  : {'isRead': true},
            );
          }
          await batch.commit();
        }
      });

  List<AppNotification> _parse(QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs
      .map((doc) => AppNotification.fromJson(doc.id, firestoreToJson(doc.data())))
      .toList();

  AppException _friendly(Object error) {
    if (error is AppException) return error;
    if (error is FirebaseException) {
      return AppException(switch (error.code) {
        'permission-denied' => 'You do not have access to notifications. Please log in again.',
        'unavailable' => 'No internet connection. Please check your network and try again.',
        _ => 'Could not load notifications. Please try again.',
      });
    }
    return const AppException('Could not load notifications. Please try again.');
  }

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run().timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const AppException('The server is taking too long to respond. Please try again.');
    } on FirebaseException catch (e) {
      throw _friendly(e);
    }
  }
}