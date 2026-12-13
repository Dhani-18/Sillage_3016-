import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/parfum.dart';
import '../services/parfum_service.dart';

/// Keadaan muat katalog untuk ditampilkan halaman katalog.
enum KatalogStatus { awal, memuat, siap, gagal }

/// State katalog parfum (Provider): data dari API, pencarian dengan
/// debounce, filter kategori aroma dan gender, tampilan list/grid,
/// dan tanda favorit.
///
/// Favorit di tahap ini masih di memori; penyimpanan permanen
/// (SQLite) menyusul pada tahap data lokal.
class KatalogProvider extends ChangeNotifier {
  KatalogProvider({ParfumService? service})
      : _service = service ?? ParfumService();

  final ParfumService _service;

  KatalogStatus _status = KatalogStatus.awal;
  List<Parfum> _items = const [];
  String? _errorMessage;
  String _query = '';
  String? _kategoriTerpilih;
  String? _genderTerpilih;
  Timer? _debounce;
  bool _gridView = false;
  final Set<int> _favoritIds = <int>{};

  KatalogStatus get status => _status;
  String? get errorMessage => _errorMessage;
  String get query => _query;
  String? get kategoriTerpilih => _kategoriTerpilih;
  String? get genderTerpilih => _genderTerpilih;
  bool get gridView => _gridView;

  /// Apakah pencarian/filter sedang aktif (untuk keadaan kosong).
  bool get adaFilterAktif =>
      _query.trim().isNotEmpty ||
      _kategoriTerpilih != null ||
      _genderTerpilih != null;

  /// Kategori aroma yang ada di katalog termuat, urut abjad.
  List<String> get daftarKategori {
    final kategori = _items.map((p) => p.kategoriAroma).toSet().toList()
      ..sort();
    return kategori;
  }

  /// Gender yang ada di katalog termuat, urut abjad.
  List<String> get daftarGender {
    final gender = _items.map((p) => p.gender).toSet().toList()..sort();
    return gender;
  }

  int get jumlahFavorit => _favoritIds.length;

  /// Parfum yang tampil setelah disaring kata pencarian (nama/brand),
  /// kategori aroma, dan gender yang terpilih.
  List<Parfum> get tampil {
    final q = _query.trim().toLowerCase();
    return _items.where((p) {
      final cocokQuery = q.isEmpty ||
          p.nama.toLowerCase().contains(q) ||
          p.brand.toLowerCase().contains(q);
      final cocokKategori =
          _kategoriTerpilih == null || p.kategoriAroma == _kategoriTerpilih;
      final cocokGender =
          _genderTerpilih == null || p.gender == _genderTerpilih;
      return cocokQuery && cocokKategori && cocokGender;
    }).toList(growable: false);
  }

  bool isFavorit(Parfum parfum) => _favoritIds.contains(parfum.id);

  /// Parfum favorit yang sudah termuat di katalog, urutan katalog.
  List<Parfum> get favoritItems => _items
      .where((parfum) => _favoritIds.contains(parfum.id))
      .toList(growable: false);

  /// Memuat katalog dari API. Panggilan berikutnya tidak mengulang
  /// unduhan kecuali [paksa] (tombol coba lagi / tarik untuk refresh).
  Future<void> muat({bool paksa = false}) async {
    if (_status == KatalogStatus.memuat) return;
    if (_status == KatalogStatus.siap && !paksa) return;

    _status = KatalogStatus.memuat;
    _errorMessage = null;
    notifyListeners();

    try {
      _items = await _service.fetchKatalog();
      _status = KatalogStatus.siap;
    } on ParfumServiceException catch (e) {
      _status = KatalogStatus.gagal;
      _errorMessage = e.message;
    } on Exception {
      _status = KatalogStatus.gagal;
      _errorMessage = 'Katalog gagal dimuat. Coba lagi nanti.';
    }
    notifyListeners();
  }

  void setQuery(String value) {
    _debounce?.cancel();
    if (_query == value) return;
    _query = value;
    notifyListeners();
  }

  /// Pencarian dengan debounce: saringan baru diterapkan setelah
  /// pengguna berhenti mengetik selama [delay], supaya daftar tidak
  /// menyaring ulang pada setiap ketikan.
  void setQueryDebounced(
    String value, {
    Duration delay = const Duration(milliseconds: 350),
  }) {
    _debounce?.cancel();
    _debounce = Timer(delay, () => setQuery(value));
  }

  void setKategori(String? kategori) {
    if (_kategoriTerpilih == kategori) return;
    _kategoriTerpilih = kategori;
    notifyListeners();
  }

  void setGender(String? gender) {
    if (_genderTerpilih == gender) return;
    _genderTerpilih = gender;
    notifyListeners();
  }

  /// Mengosongkan pencarian dan semua filter (tombol reset pada
  /// keadaan kosong).
  void resetFilter() {
    _debounce?.cancel();
    _query = '';
    _kategoriTerpilih = null;
    _genderTerpilih = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void toggleTampilan() {
    _gridView = !_gridView;
    notifyListeners();
  }

  void toggleFavorit(Parfum parfum) {
    if (!_favoritIds.remove(parfum.id)) {
      _favoritIds.add(parfum.id);
    }
    notifyListeners();
  }

  /// Menandai favorit (dipakai tombol Urungkan setelah swipe-to-delete).
  void tambahFavorit(Parfum parfum) {
    if (_favoritIds.add(parfum.id)) notifyListeners();
  }

  /// Menghapus dari favorit (swipe-to-delete dan menu tekan lama).
  void hapusFavorit(Parfum parfum) {
    if (_favoritIds.remove(parfum.id)) notifyListeners();
  }
}
