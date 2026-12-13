import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../firebase_options.dart';
import '../theme/app_colors.dart';
import 'notification_target.dart';
import 'order_notification.dart';

/// Runs in its own isolate when a push arrives while the app is in the
/// background or closed. Android shows notification messages itself, so
/// Firebase only has to be ready here.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

/// Push notifications.
/// - Subscribes to the topic the Cloud Functions send to, while a user is logged in.
/// - Saves this device's token in users/{uid}.fcmTokens (used for personal pushes).
/// - Shows an in-app banner for pushes that arrive while the app is open.
/// - Hands a tapped notification to the router so it can open the right screen.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  /// The Cloud Functions broadcast to this topic.
  static const topic = 'parallax_notifications';

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  GlobalKey<ScaffoldMessengerState>? _messengerKey;
  void Function(NotificationTarget target)? _onOpen;

  /// True once the splash is finished and the app can navigate.
  bool _ready = false;

  /// A tap that arrived while the app was still starting.
  NotificationTarget? _pending;

  Future<void> init({
    required GlobalKey<ScaffoldMessengerState> messengerKey,
    required void Function(NotificationTarget target) onOpen,
  }) async {
    _messengerKey = messengerKey;
    _onOpen = onOpen;

    try {
      FirebaseMessaging.onMessage.listen(_showBanner);
      FirebaseMessaging.onMessageOpenedApp.listen(_onTap);
      _messaging.onTokenRefresh.listen((token) => _saveToken(token));
      FirebaseAuth.instance.authStateChanges().listen(_onUserChanged);

      await _messaging.requestPermission();

      // The notification that launched the app from a closed state, if any.
      final initial = await _messaging.getInitialMessage();
      if (initial != null) _onTap(initial);
    } catch (e) {
      debugPrint('[FCM] setup failed: $e');
    }

    if (kDebugMode) {
      try {
        debugPrint('[FCM] token: ${await _messaging.getToken()}');
      } catch (e) {
        debugPrint('[FCM] no token (does the device have Google Play services?): $e');
      }
    }
  }

  /// Called by the router once the first screen is shown.
  /// Opens a notification that was tapped while the app was starting.
  void onAppStarted() {
    _ready = true;
    final target = _pending;
    _pending = null;
    if (target != null) _open(target);
  }

  /// Stops pushes to this device for the current user. Call before signing out.
  Future<void> unregisterDevice() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final token = await _messaging.getToken();
      if (token == null) return;
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set(
        {'fcmTokens': FieldValue.arrayRemove([token])},
        SetOptions(merge: true),
      ).timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint('[FCM] could not remove the token: $e');
    }
  }

  Future<void> _onUserChanged(User? user) async {
    try {
      if (user != null) {
        await _messaging.subscribeToTopic(topic);
        debugPrint('[FCM] subscribed to $topic');
        final token = await _messaging.getToken();
        if (token != null) await _saveToken(token, user: user);
      } else {
        await _messaging.unsubscribeFromTopic(topic);
        debugPrint('[FCM] unsubscribed from $topic');
      }
    } catch (e) {
      debugPrint('[FCM] could not update the subscription: $e');
    }
  }

  Future<void> _saveToken(String token, {User? user}) async {
    final owner = user ?? FirebaseAuth.instance.currentUser;
    if (owner == null) return;
    try {
      await FirebaseFirestore.instance.collection('users').doc(owner.uid).set(
        {
          'fcmTokens': FieldValue.arrayUnion([token]),
          'email': owner.email,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      debugPrint('[FCM] could not save the token: $e');
    }
  }

  void _onTap(RemoteMessage message) {
    final target = NotificationTarget.fromData(message.data);
    if (!target.canOpen) return;
    if (_ready) {
      _open(target);
    } else {
      _pending = target;
    }
  }

  void _open(NotificationTarget target) => _onOpen?.call(target);

  /// Foreground pushes are not shown by Android, so show a banner ourselves.
  void _showBanner(RemoteMessage message) {
    final messenger = _messengerKey?.currentState;
    if (messenger == null) return;

    final target = NotificationTarget.fromData(message.data);

    // The user just exported this file and already sees a message for it.
    if (target.type == 'excel_created') return;

    final n = OrderNotification.fromParts(
      title: message.notification?.title,
      body: message.notification?.body,
      data: message.data,
    );

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primaryDark,
          duration: const Duration(seconds: 6),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                n.title,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
              ),
              Text(n.body, style: const TextStyle(color: Colors.white)),
            ],
          ),
          action: target.canOpen
              ? SnackBarAction(
                  label: 'VIEW',
                  textColor: Colors.white,
                  onPressed: () => _open(target),
                )
              : null,
        ),
      );
  }
}