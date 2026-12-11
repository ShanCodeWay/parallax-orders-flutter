import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';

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
        home: const Scaffold(body: Center(child: Text('Setup OK'))),
      );
}