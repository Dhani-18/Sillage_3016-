import 'package:flutter/material.dart';

/// Tema Sillage: navy elegan dan putih agak krem, aksen emas sampanye.
///
/// Struktur halaman mengikuti pola referensi ResepKu (login/register
/// bergaris bawah, katalog list/grid, detail hero, favorit, pengaturan,
/// footer identitas), tetapi identitas warnanya khas Sillage: navy
/// sebagai warna utama, krem sebagai latar, emas tipis sebagai aksen —
/// senada dengan logo jejak aroma berbentuk S.
class AppTheme {
  AppTheme._();

  static const Color cream = Color(0xFFFAF5EC);
  static const Color creamDark = Color(0xFFEDE1CC);
  static const Color navy = Color(0xFF14264C);
  static const Color navySoft = Color(0xFF2C4472);
  static const Color navyDark = Color(0xFF0B1730);
  static const Color gold = Color(0xFFC6A15B);
  static const Color goldLight = Color(0xFFE3C98F);
  static const Color ink = Color(0xFF101B31);
  static const Color muted = Color(0xFF6E7686);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: navy,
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
        foregroundColor: navy,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: navy,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: creamDark),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        labelStyle: TextStyle(color: muted, fontSize: 14),
        prefixIconColor: navy,
        suffixIconColor: muted,
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFFD9CDB4)),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: gold, width: 1.6),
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
          backgroundColor: navy,
          foregroundColor: cream,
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
          foregroundColor: navySoft,
          textStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: navy,
        foregroundColor: goldLight,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: navyDark,
        contentTextStyle: const TextStyle(
          fontFamily: 'Poppins',
          color: cream,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }

  /// Mode gelap: navy pekat sebagai latar, krem sebagai teks, emas aksen.
  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: navy,
      brightness: Brightness.dark,
      surface: navyDark,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: navyDark,
      fontFamily: 'Poppins',
      appBarTheme: const AppBarTheme(
        backgroundColor: navyDark,
        foregroundColor: cream,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: cream,
        ),
      ),
      cardTheme: CardThemeData(
        color: navy,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: navySoft),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: navyDark,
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
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: gold,
        foregroundColor: navyDark,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        labelStyle: TextStyle(color: Color(0xFFB9C2D6), fontSize: 14),
        hintStyle: TextStyle(color: Color(0xFF8E99B3)),
        prefixIconColor: goldLight,
        suffixIconColor: Color(0xFFB9C2D6),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: navySoft),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: gold, width: 1.6),
        ),
        errorBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFFF2B8B5)),
        ),
        focusedErrorBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFFF2B8B5), width: 1.6),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: goldLight,
          textStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: navy,
        contentTextStyle: const TextStyle(
          fontFamily: 'Poppins',
          color: cream,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}

/// Warna teks yang menyesuaikan mode terang/gelap.
///
/// Halaman memakai getter ini (bukan warna tetap) supaya teks tetap
/// terbaca saat mode gelap navy aktif: teks utama menjadi krem, teks
/// aksen dan harga menjadi emas muda.
extension AppThemeColors on BuildContext {
  bool get _modeGelap => Theme.of(this).brightness == Brightness.dark;

  /// Teks utama: tinta navy di mode terang, krem di mode gelap.
  Color get teksUtama => _modeGelap ? AppTheme.cream : AppTheme.ink;

  /// Teks pendukung: abu kebiruan yang cukup kontras di kedua mode.
  Color get teksSekunder =>
      _modeGelap ? const Color(0xFFB9C2D6) : AppTheme.muted;

  /// Teks/ikon aksen: navy lembut di mode terang, emas muda di gelap.
  Color get teksAksen => _modeGelap ? AppTheme.goldLight : AppTheme.navySoft;

  /// Teks harga/judul kuat: navy di mode terang, emas muda di gelap.
  Color get teksHarga => _modeGelap ? AppTheme.goldLight : AppTheme.navy;
}
