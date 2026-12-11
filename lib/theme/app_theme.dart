import 'package:flutter/material.dart';

/// Tema Sillage: elegan parfum, mengikuti pola referensi ResepKu —
/// latar krem, aksen cokelat tua/amber, kartu membulat, tombol pill.
class AppTheme {
  AppTheme._();

  static const Color cream = Color(0xFFFAF6F0);
  static const Color creamDark = Color(0xFFF3E9DC);
  static const Color brown = Color(0xFF6D3B2A);
  static const Color brownDark = Color(0xFF4A2718);
  static const Color amber = Color(0xFFC98A3D);
  static const Color amberLight = Color(0xFFE8B86B);
  static const Color ink = Color(0xFF2B1D16);
  static const Color muted = Color(0xFF8A7364);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: amber,
      brightness: Brightness.light,
      surface: cream,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: cream,
      fontFamily: 'Poppins',
      appBarTheme: const AppBarTheme(
        backgroundColor: cream,
        foregroundColor: ink,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: ink,
        ),
      ),
      cardTheme: CardTheme(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: creamDark),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        labelStyle: TextStyle(color: muted, fontSize: 14),
        prefixIconColor: brown,
        suffixIconColor: muted,
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFFD8C4B2)),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: brown, width: 1.6),
        ),
        errorBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFFB3261E)),
        ),
        focusedErrorBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFFB3261E), width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: brown,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: brown,
          textStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: brownDark,
        contentTextStyle: const TextStyle(
          fontFamily: 'Poppins',
          color: Colors.white,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}
