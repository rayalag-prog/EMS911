import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/admin_dashboard.dart';
import 'screens/paramedico_dashboard.dart';
import 'screens/lider_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const EMS911App());
}

class EMS911App extends StatelessWidget {
  const EMS911App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EMS911',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF003366)),
        useMaterial3: true,
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/admin': (context) => const AdminDashboard(),
        '/lider': (context) => const LiderDashboard(),
        '/paramedico': (context) => const ParamedicoDashboard(),
      },
    );
  }
}