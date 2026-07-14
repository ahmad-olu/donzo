import 'package:flutter/material.dart';

class AppTheme {
  const AppTheme._();

  static const accent = Color(0xFF46685B);
  static const darkAccent = Color(0xFF7DA08F);

  static ThemeData light() {
    return ThemeData(
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFFAFAF8),
        elevation: 0,
      ),
      colorScheme: ColorScheme.fromSeed(seedColor: accent),
      scaffoldBackgroundColor: const Color(0xFFFAFAF8),
      useMaterial3: true,
    );
  }

  static ThemeData dark() {
    return ThemeData(
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF111312),
        elevation: 0,
      ),
      colorScheme: ColorScheme.fromSeed(
        brightness: Brightness.dark,
        seedColor: darkAccent,
      ),
      scaffoldBackgroundColor: const Color(0xFF111312),
      useMaterial3: true,
    );
  }
}
