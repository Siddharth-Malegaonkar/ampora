import 'package:ampora/provider/MapStation_Provider.dart';

import 'package:ampora/provider/Vehicle_Provider.dart';
import 'package:ampora/view/BottomNavigation_Screen.dart';
import 'package:ampora/view/Profile_Screen.dart';

import 'package:ampora/view/Splash_Screen.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: "REMOVED_GOOGLE_API_KEY",
      appId: "1:785635607235:android:e4b2e8c4cf5725ab5cd876",
      messagingSenderId: "785635607235",
      projectId: "ampora-244ad",
    ),
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => VehicleProvider()),

        ChangeNotifierProvider(create: (_) => MapStationProvider()),
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ampora',
      home: AmporaSplashScreen(),
    );
  }
}
