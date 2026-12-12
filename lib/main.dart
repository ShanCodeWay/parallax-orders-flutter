import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/repository/auth_repository.dart';
import 'features/auth/view/login_view.dart';
import 'features/auth/viewmodel/login_viewmodel.dart';
import 'features/dashboard/repository/dashboard_repository.dart';
import 'features/dashboard/view/dashboard_view.dart';
import 'features/dashboard/viewmodel/dashboard_viewmodel.dart';
import 'features/splash/view/splash_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Parallax Orders',
        theme: AppTheme.light,
        debugShowCheckedModeBanner: false,
        home: Builder(
          builder: (context) => SplashView(
            onFinished: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const _LoginRoute()),
            ),
          ),
        ),
      );
}

class _LoginRoute extends StatelessWidget {
  const _LoginRoute();

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (_) => LoginViewModel(AuthRepository()),
        child: Builder(
          builder: (context) => LoginView(
            onLoggedIn: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => ChangeNotifierProvider(
                  create: (_) => DashboardViewModel(DashboardRepository())..load(),
                  child: const DashboardView(),
                ),
              ),
            ),
          ),
        ),
      );
}