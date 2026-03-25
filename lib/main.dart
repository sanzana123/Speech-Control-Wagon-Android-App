import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/connect_screen.dart';

void main() {
  runApp(const WagonApp());
}

class WagonApp extends StatelessWidget {
  const WagonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: "/",
      routes: {
        "/": (_) => const LoginScreen(),
        "/connect": (_) => const ConnectScreen(),
      },
    );
  }
}