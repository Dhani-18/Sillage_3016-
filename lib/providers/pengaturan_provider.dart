import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pengaturan aplikasi yang disimpan dengan shared_preferences.
///
/// Saat ini yang disimpan adalah mode gelap (tema navy pekat) dengan
/// kunci [kunciModeGelap]; pilihan tampilan grid katalog disimpan
/// terpisah oleh `KatalogProvider` dengan kunci `tampilan_grid`.
/// Keduanya dibaca lagi saat aplikasi dibuka, jadi pilihan pengguna
/// tidak hilang setelah aplikasi ditutup.
class PengaturanProvider extends ChangeNotifier {
  PengaturanProvider() {
    _muat();
  }

  static const String kunciModeGelap = 'mode_gelap';

  bool _modeGelap = false;

  bool get modeGelap => _modeGelap;

  ThemeMode get themeMode => _modeGelap ? ThemeMode.dark : ThemeMode.light;

  Future<void> _muat() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tersimpan = prefs.getBool(kunciModeGelap) ?? false;
      if (tersimpan != _modeGelap) {
        _modeGelap = tersimpan;
        notifyListeners();
      }
    } on Object {
      // shared_preferences tidak tersedia (mis. pengujian tanpa
      // plugin): aplikasi jalan dengan mode terang bawaan.
    }
  }

  /// Mengganti mode gelap/terang dan menyimpannya.
  Future<void> setModeGelap(bool aktif) async {
    if (_modeGelap == aktif) return;
    _modeGelap = aktif;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(kunciModeGelap, aktif);
    } on Object {
      // Gagal menyimpan: pilihan tetap berlaku selama sesi ini.
    }
  }
}
