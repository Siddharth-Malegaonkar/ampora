// lib/Theme_Provider.dart
import 'package:flutter/material.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;
  ThemeMode get themeMode => _themeMode;

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  ThemeData get lightTheme => FlexThemeData.light(
        scheme: FlexScheme.mango, // pick a bright scheme (change if you want)
        useMaterial3: true,
        surfaceMode: FlexSurfaceMode.level,
        blendLevel: 6,
      );

  ThemeData get darkTheme => FlexThemeData.dark(
        scheme: FlexScheme.mango, // same palette but dark mode
        useMaterial3: true,
        surfaceMode: FlexSurfaceMode.level,
        blendLevel: 18,
      );
}
