import 'package:flutter_test/flutter_test.dart';
import 'package:sillage_3016/models/parfum.dart';
import 'package:sillage_3016/providers/katalog_provider.dart';
import 'package:sillage_3016/services/local_database.dart';
import 'package:sillage_3016/services/parfum_service.dart';

Parfum _parfum(int id, String nama, String brand) {
  return Parfum(
    id: id,
    nama: nama,
    brand: brand,
    kategoriAroma: 'Oriental',
    konsentrasi: 'EDP',
    gender: 'Unisex',
    ukuranMl: 50,
    hargaContohRupiah: 4200000,
    stok: 8,
    ratingContoh: 4.8,
    topNotes: 'daun tembakau, rempah',
    middleNotes: 'vanilla, kakao',
    baseNotes: 'kayu, buah kering',
    deskripsi: 'Hangat dan mewah.',
    foto: '',
  );
}

class _FakeService extends ParfumService {
  _FakeService(this.items);

  final List<Parfum> items;

  @override
  Future<List<Parfum>> fetchKatalog() async => items;
}

/// Penyimpanan favorit palsu di memori: satu instance dipakai bersama
/// oleh dua provider untuk meniru aplikasi ditutup lalu dibuka lagi
/// dengan basis data SQLite yang sama.
class _FakeFavoritStore implements FavoritStore {
  final Map<int, Parfum> _tersimpan = <int, Parfum>{};

  @override
  Future<List<Parfum>> muatFavorit() async =>
      _tersimpan.values.toList(growable: false);

  @override
  Future<void> simpanFavorit(Parfum parfum) async {
    _tersimpan[parfum.id] = parfum;
  }

  @override
  Future<void> hapusFavorit(int parfumId) async {
    _tersimpan.remove(parfumId);
  }

  @override
  Future<void> hapusSemuaFavorit() async {
    _tersimpan.clear();
  }
}

void main() {
  final contoh = [
    _parfum(1, 'Tobacco Vanille', 'Tom Ford'),
    _parfum(3, 'Sauvage', 'Dior'),
  ];

  test('skema basis data lokal jelas nama dan versinya', () {
    expect(LocalDatabase.namaDatabase, 'sillage_3016.db');
    expect(LocalDatabase.versiDatabase, 1);
    expect(LocalDatabase.tabelFavorit, 'favorit');
  });

  test('favorit tersimpan dan tetap ada setelah aplikasi dibuka lagi',
      () async {
    final store = _FakeFavoritStore();

    final sesiPertama = KatalogProvider(
      service: _FakeService(contoh),
      favoritStore: store,
    );
    await sesiPertama.muat();
    await sesiPertama.toggleFavorit(contoh.first);
    await sesiPertama.toggleFavorit(contoh.last);
    expect(sesiPertama.jumlahFavorit, 2);

    // Provider baru dengan store yang sama = aplikasi dibuka lagi.
    final sesiKedua = KatalogProvider(
      service: _FakeService(contoh),
      favoritStore: store,
    );
    await sesiKedua.muat();

    expect(sesiKedua.isFavorit(contoh.first), isTrue);
    expect(sesiKedua.favoritItems.map((p) => p.nama), [
      'Tobacco Vanille',
      'Sauvage',
    ]);
    // Salinan data favorit lengkap, bukan hanya id.
    expect(sesiKedua.favoritItems.first.brand, 'Tom Ford');
    expect(sesiKedua.favoritItems.first.hargaContohRupiah, 4200000);
  });

  test('menghapus favorit ikut menghapusnya dari penyimpanan', () async {
    final store = _FakeFavoritStore();
    final provider = KatalogProvider(
      service: _FakeService(contoh),
      favoritStore: store,
    );
    await provider.muat();
    await provider.tambahFavorit(contoh.first);
    await provider.hapusFavorit(contoh.first);

    final dibukaLagi = KatalogProvider(
      service: _FakeService(contoh),
      favoritStore: store,
    );
    await dibukaLagi.muat();
    expect(dibukaLagi.jumlahFavorit, 0);
    expect(dibukaLagi.favoritItems, isEmpty);
  });
}
