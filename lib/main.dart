import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/qras_provider.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const QrasApp());
}

class QrasApp extends StatelessWidget {
  const QrasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => QrasProvider()..loadAll(),
      child: MaterialApp(
        title: 'QRAS — Quick Responsible Code Attendance Solution',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const HomeScreen(),
      ),
    );
  }
}
