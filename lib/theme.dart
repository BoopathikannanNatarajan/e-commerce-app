import 'package:flutter/material.dart';

final Color kPrimary = Color(0xFF0A8754);
final Color kPrimaryVariant = Color(0xFF067A46); // Not used yet
final Color kSecondary = Color(0xFFFFB703);
final Color kBackground = Color(0xFFF6F6F9);

ThemeData appTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: kPrimary,
      primary: kPrimary,
      secondary: kSecondary,
      background: kBackground, // Deprecated, but okay for now
    ),
    scaffoldBackgroundColor: kBackground,
    appBarTheme: AppBarTheme(
      elevation: 0,
      backgroundColor: kPrimary,
      foregroundColor: Colors.white,
      centerTitle: true,
    ),
    // cardTheme: CardTheme(
    //   shape: RoundedRectangleBorder(
    //     borderRadius: BorderRadius.circular(14),
    //   ),
    //   elevation: 4,
    //   margin: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
    // ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: EdgeInsets.symmetric(vertical: 14, horizontal: 20),
      ),
    ),
    textTheme: TextTheme(
      titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      bodyLarge: TextStyle(fontSize: 16),
      bodyMedium: TextStyle(fontSize: 14),
    ),
  );
}