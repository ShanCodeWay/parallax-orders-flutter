import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/load_state.dart';
import '../model/app_notification.dart';
import '../repository/notifications_repository.dart';

/// App-wide notification state: feeds the bell badge, the drawer badge and the
/// notification list. It follows the logged-in user (see main.dart).
class NotificationsViewModel extends ChangeNotifier {
  NotificationsViewModel(this._repository);

  final NotificationsRepository _repository;

  LoadState state = LoadState.success;
  List<AppNotification> items = [];
  String? errorMessage;

  String? _uid;
  StreamSubscription<List<AppNotification>>? _subscription;

  /// Notifications tapped in a push before the list had loaded.
  final Set<String> _pendingReadIds = {};

  int get unreadCount => items.where(isUnread).length;

  bool isUnread(AppNotification notification) => !notification.isReadBy(_uid);

  /// Starts following [uid]'s notifications, or clears everything when it is null (logged out).
  void bind(String? uid) {
    if (uid == _uid) return;
    _subscription?.cancel();
    _subscription = null;
    _uid = uid;
    items = [];
    errorMessage = null;
    _pendingReadIds.clear();

    if (uid == null) {
      state = LoadState.success;
      notifyListeners();
      return;
    }
    _listen(uid);
  }

  void retry() {
    final uid = _uid;
    if (uid == null) return;
    _subscription?.cancel();
    _listen(uid);
  }

  void _listen(String uid) {
    state = LoadState.loading;
    notifyListeners();

    _subscription = _repository.watch(uid).listen(
      (list) {
        items = list;
        errorMessage = null;
        state = LoadState.success;

        if (_pendingReadIds.isNotEmpty) {
          final ids = Set<String>.of(_pendingReadIds);
          _pendingReadIds.clear();
          for (final n in items.where((n) => ids.contains(n.id))) {
            unawaited(markRead(n));
          }
        }
        notifyListeners();
      },
      onError: (Object error) {
        errorMessage = friendlyMessage(
          error,
          fallback: 'Could not load notifications. Please try again.',
        );
        state = LoadState.error;
        notifyListeners();
      },
    );
  }

  /// Marks one notification as read. Returns false if it could not be saved.
  Future<bool> markRead(AppNotification notification) async {
    final uid = _uid;
    if (uid == null || !isUnread(notification)) return true;
    try {
      await _repository.markRead(notification, uid);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Used when a push is tapped: the list may not have loaded yet.
  Future<void> markReadById(String id) async {
    final match = items.where((n) => n.id == id);
    if (match.isEmpty) {
      _pendingReadIds.add(id);
      return;
    }
    await markRead(match.first);
  }

  /// Marks every unread notification as read. Returns an error message, or null on success.
  Future<String?> markAllRead() async {
    final uid = _uid;
    if (uid == null) return null;
    final unread = items.where(isUnread).toList();
    if (unread.isEmpty) return null;
    try {
      await _repository.markAllRead(unread, uid);
      return null;
    } catch (e) {
      return friendlyMessage(e, fallback: 'Could not mark notifications as read.');
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}