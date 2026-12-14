import 'package:flutter/material.dart';

class CosmicTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0B0D19),
      primaryColor: const Color(0xFF8A2BE2),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF8A2BE2),
        secondary: Color(0xFFFFD700),
        surface: Color(0xFF14172A),
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Colors.white),
        bodyMedium: TextStyle(color: Colors.white70),
      ),
    );
  }
}