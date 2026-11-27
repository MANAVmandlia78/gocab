import 'package:flutter/material.dart';
import 'splash_screen.dart';
import 'registration/login_screen.dart';
import 'registration/signup_screen.dart';
import 'screens/customer/home_screen.dart';

void main() {
  runApp(const GoCabApp());
}

class GoCabApp extends StatelessWidget {
  const GoCabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GoCab',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8F8F8),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFFC107),
          primary: const Color(0xFFFFC107),
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF202020),
          elevation: 0,
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignUpScreen(),
        '/customer/home': (context) => const HomeScreen(),
      },
    );
  }
}
