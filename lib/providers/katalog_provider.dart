import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/parfum.dart';
import '../services/local_database.dart';
import '../services/parfum_service.dart';

/// Keadaan muat katalog untuk ditampilkan halaman katalog.
enum KatalogStatus { awal, memuat, siap, gagal }

/// State katalog parfum (Provider): data dari API, pencarian dengan
/// debounce, filter kategori aroma dan gender, tampilan list/grid,
/// dan tanda favorit.
///
/// Favorit disimpan permanen di SQLite lewat [FavoritStore] (tabel
/// `favorit` pada `LocalDatabase`), jadi tetap ada setelah aplikasi
/// ditutup dan dibuka lagi. Di memori, favorit dipegang sebagai peta
/// id -> parfum supaya halaman favorit bisa menampilkan salinan
/// datanya walaupun katalog dari API belum termuat.
class KatalogProvider extends ChangeNotifier {
  KatalogProvider({ParfumService? service, FavoritStore? favoritStore})
      : _service = service ?? ParfumService(),
        _favoritStore = favoritStore ?? LocalDatabase();

  /// Kunci shared_preferences untuk pilihan tampilan grid katalog.
  static const String kunciTampilanGrid = 'tampilan_grid';

  final ParfumService _service;
  final FavoritStore _favoritStore;

  KatalogStatus _status = KatalogStatus.awal;
  List<Parfum> _items = const [];
  String? _errorMessage;
  String _query = '';
  String? _kategoriTerpilih;
  String? _genderTerpilih;
  Timer? _debounce;
  bool _gridView = false;
  final Map<int, Parfum> _favorit = <int, Parfum>{};
  bool _favoritDimuat = false;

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

  int get jumlahFavorit => _favorit.length;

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

  bool isFavorit(Parfum parfum) => _favorit.containsKey(parfum.id);

  /// Parfum favorit tersimpan, urut waktu ditambahkan.
  List<Parfum> get favoritItems => _favorit.values.toList(growable: false);

  /// Memuat katalog dari API. Panggilan berikutnya tidak mengulang
  /// unduhan kecuali [paksa] (tombol coba lagi / tarik untuk refresh).
  Future<void> muat({bool paksa = false}) async {
    if (_status == KatalogStatus.memuat) return;
    if (_status == KatalogStatus.siap && !paksa) return;

    _status = KatalogStatus.memuat;
    _errorMessage = null;
    notifyListeners();

    await _muatFavorit();
    // Pilihan grid dimuat tanpa memblokir katalog; tampilan menyusul
    // berubah begitu preferensinya terbaca.
    _muatTampilanGrid();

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

  /// Memuat pilihan tampilan grid dari shared_preferences.
  Future<void> _muatTampilanGrid() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tersimpan = prefs.getBool(kunciTampilanGrid);
      if (tersimpan != null && tersimpan != _gridView) {
        _gridView = tersimpan;
        notifyListeners();
      }
    } on Object {
      // shared_preferences tidak tersedia: pakai tampilan list bawaan.
    }
  }

  /// Mengganti tampilan katalog list/grid dan menyimpan pilihannya
  /// dengan shared_preferences, jadi tetap sama setelah aplikasi
  /// ditutup dan dibuka lagi.
  Future<void> setGridView(bool grid) async {
    if (_gridView == grid) return;
    _gridView = grid;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(kunciTampilanGrid, grid);
    } on Object {
      // Gagal menyimpan: pilihan tetap berlaku selama sesi ini.
    }
  }

  Future<void> toggleTampilan() => setGridView(!_gridView);

  /// Memuat favorit dari SQLite sekali saja. Kegagalan membaca basis
  /// data lokal tidak menggagalkan katalog: favorit mulai dari kosong
  /// dan dicoba lagi pada pemuatan berikutnya.
  Future<void> _muatFavorit() async {
    if (_favoritDimuat) return;
    try {
      final tersimpan = await _favoritStore.muatFavorit();
      for (final parfum in tersimpan) {
        _favorit[parfum.id] = parfum;
      }
      _favoritDimuat = true;
    } on Object {
      // Basis data lokal tidak tersedia (mis. pengujian tanpa plugin);
      // katalog tetap jalan, favorit sesi ini dipegang di memori.
    }
  }

  /// Menandai/menghapus favorit dan menyimpannya ke SQLite.
  ///
  /// Tampilan diperbarui lebih dulu (optimistis) supaya ketukan hati
  /// terasa langsung; penulisan ke basis data menyusul.
  Future<void> toggleFavorit(Parfum parfum) async {
    if (_favorit.containsKey(parfum.id)) {
      await hapusFavorit(parfum);
    } else {
      await tambahFavorit(parfum);
    }
  }

  /// Menandai favorit (dipakai tombol Urungkan setelah swipe-to-delete).
  Future<void> tambahFavorit(Parfum parfum) async {
    if (_favorit.containsKey(parfum.id)) return;
    _favorit[parfum.id] = parfum;
    notifyListeners();
    try {
      await _favoritStore.simpanFavorit(parfum);
    } on Object {
      // Gagal menulis ke SQLite: tanda favorit tetap berlaku sesi ini.
    }
  }

  /// Menghapus dari favorit (swipe-to-delete dan menu tekan lama).
  Future<void> hapusFavorit(Parfum parfum) async {
    if (_favorit.remove(parfum.id) == null) return;
    notifyListeners();
    try {
      await _favoritStore.hapusFavorit(parfum.id);
    } on Object {
      // Gagal menghapus dari SQLite: penghapusan tetap berlaku sesi ini.
    }
  }

  /// Menghapus seluruh favorit dari memori dan SQLite
  /// (tombol Hapus Semua Favorit di halaman pengaturan).
  Future<void> hapusSemuaFavorit() async {
    if (_favorit.isEmpty) return;
    _favorit.clear();
    notifyListeners();
    try {
      await _favoritStore.hapusSemuaFavorit();
    } on Object {
      // Gagal menghapus dari SQLite: penghapusan tetap berlaku sesi ini.
    }
  }
}
