import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sillage_3016/models/parfum.dart';
import 'package:sillage_3016/pages/favorit_page.dart';
import 'package:sillage_3016/providers/katalog_provider.dart';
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

void main() {
  final contoh = [
    _parfum(1, 'Tobacco Vanille', 'Tom Ford'),
    _parfum(3, 'Sauvage', 'Dior'),
  ];

  Future<KatalogProvider> providerDenganFavorit() async {
    final provider = KatalogProvider(service: _FakeService(contoh));
    await provider.muat();
    provider.toggleFavorit(contoh.first);
    provider.toggleFavorit(contoh.last);
    return provider;
  }

  Widget app(KatalogProvider provider) {
    return ChangeNotifierProvider<KatalogProvider>.value(
      value: provider,
      child: const MaterialApp(home: FavoritPage()),
    );
  }

  test('favoritItems mengikuti katalog dan bisa dihapus/ditambah lagi',
      () async {
    final provider = await providerDenganFavorit();

    expect(provider.favoritItems.map((p) => p.nama), [
      'Tobacco Vanille',
      'Sauvage',
    ]);

    provider.hapusFavorit(contoh.first);
    expect(provider.favoritItems.single.nama, 'Sauvage');

    provider.tambahFavorit(contoh.first);
    expect(provider.jumlahFavorit, 2);
  });

  testWidgets('halaman favorit kosong menampilkan petunjuk', (tester) async {
    final provider = KatalogProvider(service: _FakeService(contoh));
    await provider.muat();

    await tester.pumpWidget(app(provider));
    await tester.pumpAndSettle();

    expect(find.text('Favorit'), findsOneWidget);
    expect(find.textContaining('Belum ada parfum favorit'), findsOneWidget);
  });

  testWidgets('swipe-to-delete menghapus favorit dan bisa diurungkan',
      (tester) async {
    final provider = await providerDenganFavorit();
    await tester.pumpWidget(app(provider));
    await tester.pumpAndSettle();

    expect(find.text('Tobacco Vanille'), findsOneWidget);
    expect(find.byType(Dismissible), findsNWidgets(2));

    await tester.drag(find.text('Tobacco Vanille'), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('Tobacco Vanille'), findsNothing);
    expect(provider.isFavorit(contoh.first), isFalse);
    expect(find.text('Urungkan'), findsOneWidget);

    await tester.tap(find.text('Urungkan'));
    await tester.pumpAndSettle();

    expect(find.text('Tobacco Vanille'), findsOneWidget);
    expect(provider.isFavorit(contoh.first), isTrue);
  });

  testWidgets('tekan lama membuka menu detail dan hapus', (tester) async {
    final provider = await providerDenganFavorit();
    await tester.pumpWidget(app(provider));
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Sauvage'));
    await tester.pumpAndSettle();

    expect(find.text('Lihat Detail'), findsOneWidget);
    expect(find.text('Hapus dari Favorit'), findsOneWidget);

    await tester.tap(find.text('Hapus dari Favorit'));
    await tester.pumpAndSettle();

    expect(find.text('Sauvage'), findsNothing);
    expect(provider.isFavorit(contoh.last), isFalse);
  });
}
