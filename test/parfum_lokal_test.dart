import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sillage_3016/models/parfum.dart';
import 'package:sillage_3016/pages/detail_parfum_page.dart';
import 'package:sillage_3016/pages/form_parfum_lokal_page.dart';
import 'package:sillage_3016/providers/katalog_provider.dart';
import 'package:sillage_3016/services/local_database.dart';
import 'package:sillage_3016/services/parfum_service.dart';

Parfum _parfum(int id, String nama, String brand) {
  return Parfum(
    id: id,
    nama: nama,
    brand: brand,
    kategoriAroma: 'Woody',
    konsentrasi: 'EDP',
    gender: 'Unisex',
    ukuranMl: 50,
    hargaContohRupiah: 350000,
    stok: 5,
    ratingContoh: 4.5,
    topNotes: 'bergamot',
    middleNotes: 'lavender',
    baseNotes: 'kayu cedar',
    deskripsi: 'Parfum lokal contoh.',
    foto: '',
  );
}

class _FakeService extends ParfumService {
  _FakeService(this.items);

  final List<Parfum> items;

  @override
  Future<List<Parfum>> fetchKatalog() async => items;
}

/// Penyimpanan lokal palsu di memori yang meniru SQLite: id lokal
/// memakai offset yang sama dan data bertahan antar-provider.
class _FakeLocalStore implements FavoritStore, ParfumLokalStore {
  final Map<int, Parfum> _favorit = <int, Parfum>{};
  final Map<int, Parfum> _lokal = <int, Parfum>{};
  int _berikutnya = 1;

  @override
  Future<List<Parfum>> muatFavorit() async =>
      _favorit.values.toList(growable: false);

  @override
  Future<void> simpanFavorit(Parfum parfum) async {
    _favorit[parfum.id] = parfum;
  }

  @override
  Future<void> hapusFavorit(int parfumId) async {
    _favorit.remove(parfumId);
  }

  @override
  Future<void> hapusSemuaFavorit() async {
    _favorit.clear();
  }

  @override
  Future<List<Parfum>> muatParfumLokal() async =>
      _lokal.values.toList().reversed.toList(growable: false);

  @override
  Future<Parfum> tambahParfumLokal(Parfum parfum) async {
    final tersimpan = parfum.copyWith(id: Parfum.idLokalOffset + _berikutnya++);
    _lokal[tersimpan.id] = tersimpan;
    return tersimpan;
  }

  @override
  Future<void> ubahParfumLokal(Parfum parfum) async {
    _lokal[parfum.id] = parfum;
  }

  @override
  Future<void> hapusParfumLokal(int parfumId) async {
    _lokal.remove(parfumId);
  }
}

void main() {
  final dariApi = [_parfum(1, 'Tobacco Vanille', 'Tom Ford')];

  KatalogProvider buatProvider(_FakeLocalStore store) {
    return KatalogProvider(
      service: _FakeService(dariApi),
      favoritStore: store,
    );
  }

  test('CRUD parfum lokal menyatu di katalog dan bertahan', () async {
    final store = _FakeLocalStore();
    final katalog = buatProvider(store);
    await katalog.muat();
    expect(katalog.tampil, hasLength(1));

    // Tambah: tampil paling depan dengan id lokal.
    final tersimpan =
        await katalog.tambahParfumLokal(_parfum(0, 'Senja di Padang', 'Lokal'));
    expect(tersimpan.isLokal, isTrue);
    expect(katalog.tampil.first.nama, 'Senja di Padang');
    expect(katalog.tampil, hasLength(2));

    // Ikut pencarian dan filter kategori.
    katalog.setQuery('senja');
    expect(katalog.tampil.single.nama, 'Senja di Padang');
    katalog.setQuery('');
    katalog.setKategori('Woody');
    expect(katalog.tampil, hasLength(2));
    katalog.setKategori(null);

    // Ubah: nama baru tampil, salinan favorit ikut berubah.
    await katalog.tambahFavorit(tersimpan);
    final diubah = tersimpan.copyWith(nama: 'Senja di Bukittinggi');
    await katalog.ubahParfumLokal(diubah);
    expect(katalog.tampil.first.nama, 'Senja di Bukittinggi');
    expect(katalog.favoritItems.single.nama, 'Senja di Bukittinggi');

    // Bertahan setelah aplikasi dibuka lagi (provider baru, store sama).
    final dibukaLagi = buatProvider(store);
    await dibukaLagi.muat();
    expect(dibukaLagi.parfumLokal.single.nama, 'Senja di Bukittinggi');
    expect(dibukaLagi.jumlahFavorit, 1);

    // Hapus: hilang dari katalog dan dari favorit.
    await dibukaLagi.hapusParfumLokal(diubah);
    expect(dibukaLagi.tampil, hasLength(1));
    expect(dibukaLagi.jumlahFavorit, 0);
  });

  testWidgets('form tambah parfum lokal menyimpan ke katalog', (tester) async {
    final katalog = buatProvider(_FakeLocalStore());
    await katalog.muat();

    await tester.pumpWidget(
      ChangeNotifierProvider<KatalogProvider>.value(
        value: katalog,
        child: const MaterialApp(home: FormParfumLokalPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tambah Parfum Lokal'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama Parfum'),
      'Hujan di Kampus',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Brand'),
      'Racikan Sendiri',
    );
    for (var i = 0; i < 3; i++) {
      if (find.text('Simpan Parfum Lokal').evaluate().isNotEmpty) break;
      await tester.drag(find.byType(ListView), const Offset(0, -700));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Simpan Parfum Lokal'));
    await tester.pumpAndSettle();

    expect(katalog.parfumLokal.single.nama, 'Hujan di Kampus');
    expect(katalog.tampil.first.brand, 'Racikan Sendiri');
  });

  testWidgets('menu detail parfum lokal bisa menghapus', (tester) async {
    final katalog = buatProvider(_FakeLocalStore());
    await katalog.muat();
    final lokal =
        await katalog.tambahParfumLokal(_parfum(0, 'Senja di Padang', 'Lokal'));

    await tester.pumpWidget(
      ChangeNotifierProvider<KatalogProvider>.value(
        value: katalog,
        child: MaterialApp(home: DetailParfumPage(parfum: lokal)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Parfum Lokal'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    expect(find.text('Ubah Parfum Lokal'), findsOneWidget);
    expect(find.text('Hapus Parfum Lokal'), findsOneWidget);

    await tester.tap(find.text('Hapus Parfum Lokal'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus parfum lokal?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tester.pumpAndSettle();

    expect(katalog.parfumLokal, isEmpty);
    expect(katalog.tampil, hasLength(1));
  });
}
