import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'routes.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/home_page.dart';
import 'pages/health_profile_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables
  await dotenv.load(fileName: ".env");

  // Note: Removed setMockInitialValues to allow proper persistence on web
  final prefs = await SharedPreferences.getInstance();
  final bool loggedIn = prefs.getBool('logged_in') ?? false;

  runApp(MyApp(initialRoute: loggedIn ? routeHome : routeLogin));
}

class MyApp extends StatelessWidget {
  final String initialRoute;
  const MyApp({required this.initialRoute, super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'test2',
      debugShowCheckedModeBanner: false,
      initialRoute: initialRoute,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF1E1E1E),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        fontFamily: 'Roboto',
      ),
      routes: {
        routeLogin: (context) => const LoginPageWrapper(),
        routeRegister: (context) => const RegisterPageWrapper(),
        routeHome: (context) => const HomePageWrapper(),
        routeHealthProfile: (context) => const HealthProfilePageWrapper(),
      },
    );
  }
}
