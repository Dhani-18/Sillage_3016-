import 'package:flutter/foundation.dart';

import '../models/parfum.dart';
import '../services/parfum_service.dart';

/// Keadaan muat katalog untuk ditampilkan halaman katalog.
enum KatalogStatus { awal, memuat, siap, gagal }

/// State katalog parfum (Provider): data dari API, pencarian,
/// tampilan list/grid, dan tanda favorit.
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
  bool _gridView = false;
  final Set<int> _favoritIds = <int>{};

  KatalogStatus get status => _status;
  String? get errorMessage => _errorMessage;
  String get query => _query;
  bool get gridView => _gridView;
  int get jumlahFavorit => _favoritIds.length;

  /// Parfum yang tampil setelah disaring kata pencarian (nama/brand).
  List<Parfum> get tampil {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _items;
    return _items
        .where(
          (p) =>
              p.nama.toLowerCase().contains(q) ||
              p.brand.toLowerCase().contains(q),
        )
        .toList(growable: false);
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
    if (_query == value) return;
    _query = value;
    notifyListeners();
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
