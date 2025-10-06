import 'package:ampora/Home_Screen.dart';
import 'package:ampora/Splash_Screen.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: AmporaSplashScreen());
  }
}
