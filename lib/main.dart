import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/router/app_keys.dart';
import 'core/router/app_router.dart';
import 'core/router/notification_router.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'features/notifications/repository/notifications_repository.dart';
import 'features/notifications/viewmodel/notifications_viewmodel.dart';
import 'features/splash/view/splash_view.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // One notification list for the whole app: it feeds the bell, the drawer and the list screen.
  final notifications = NotificationsViewModel(NotificationsRepository());
  FirebaseAuth.instance
      .authStateChanges()
      .listen((user) => notifications.bind(user?.uid));

  runApp(ChangeNotifierProvider.value(value: notifications, child: const App()));

  // Not awaited: asking for permission must not delay the first frame.
  unawaited(
    NotificationService.instance.init(
      messengerKey: messengerKey,
      onOpen: NotificationRouter.open,
    ),
  );
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Parallax Orders',
        theme: AppTheme.light,
        debugShowCheckedModeBanner: false,
        navigatorKey: navigatorKey,
        scaffoldMessengerKey: messengerKey,
        home: Builder(
          builder: (context) => SplashView(
            // Decides between Dashboard and Login from the saved session.
            onFinished: () => AppNavigator.startApp(context),
          ),
        ),
      );
}