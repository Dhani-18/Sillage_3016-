import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sillage_3016/models/parfum.dart';
import 'package:sillage_3016/pages/katalog_page.dart';
import 'package:sillage_3016/providers/katalog_provider.dart';
import 'package:sillage_3016/services/parfum_service.dart';

Parfum _parfum(
  int id,
  String nama,
  String brand, {
  required String kategori,
  required String gender,
}) {
  return Parfum(
    id: id,
    nama: nama,
    brand: brand,
    kategoriAroma: kategori,
    konsentrasi: 'EDP',
    gender: gender,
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
    _parfum(
      1,
      'Tobacco Vanille',
      'Tom Ford',
      kategori: 'Oriental',
      gender: 'Unisex',
    ),
    _parfum(3, 'Sauvage', 'Dior', kategori: 'Fresh', gender: 'Pria'),
    _parfum(5, 'Libre', 'YSL', kategori: 'Floral', gender: 'Wanita'),
  ];

  Future<KatalogProvider> providerSiap() async {
    final provider = KatalogProvider(service: _FakeService(contoh));
    await provider.muat();
    return provider;
  }

  test('filter kategori dan gender menyaring katalog', () async {
    final provider = await providerSiap();

    expect(provider.daftarKategori, ['Floral', 'Fresh', 'Oriental']);
    expect(provider.daftarGender, ['Pria', 'Unisex', 'Wanita']);
    expect(provider.tampil, hasLength(3));

    provider.setKategori('Fresh');
    expect(provider.tampil.single.nama, 'Sauvage');
    expect(provider.adaFilterAktif, isTrue);

    provider.setGender('Wanita');
    expect(provider.tampil, isEmpty);

    provider.resetFilter();
    expect(provider.tampil, hasLength(3));
    expect(provider.adaFilterAktif, isFalse);
    expect(provider.kategoriTerpilih, isNull);
    expect(provider.genderTerpilih, isNull);
  });

  test('pencarian debounce baru menyaring setelah jeda', () async {
    final provider = await providerSiap();

    provider.setQueryDebounced(
      'dior',
      delay: const Duration(milliseconds: 20),
    );
    // Belum diterapkan selama pengguna masih "mengetik".
    expect(provider.tampil, hasLength(3));

    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(provider.query, 'dior');
    expect(provider.tampil.single.nama, 'Sauvage');
  });

  testWidgets(
    'tombol filter menyaring, keadaan kosong punya tombol reset',
    (tester) async {
      final provider = await providerSiap();
      await tester.pumpWidget(
        ChangeNotifierProvider<KatalogProvider>.value(
          value: provider,
          child: const MaterialApp(home: KatalogPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tobacco Vanille'), findsOneWidget);
      expect(find.text('Sauvage'), findsOneWidget);

      // Pilihan filter dibuka lewat tombol Filter.
      await tester.tap(find.text('Filter'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Fresh'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Selesai'));
      await tester.pumpAndSettle();
      expect(find.text('Sauvage'), findsOneWidget);
      expect(find.text('Tobacco Vanille'), findsNothing);

      // Kombinasi Fresh + Wanita tidak punya hasil: keadaan kosong.
      await tester.tap(find.text('Filter (1)'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Wanita'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Selesai'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Tidak ada parfum yang cocok'),
        findsOneWidget,
      );

      await tester.tap(find.widgetWithText(FilledButton, 'Reset Filter'));
      await tester.pumpAndSettle();
      expect(find.text('Tobacco Vanille'), findsOneWidget);
      expect(find.text('Sauvage'), findsOneWidget);
    },
  );

  testWidgets('pencarian di katalog menunggu debounce', (tester) async {
    final provider = await providerSiap();
    await tester.pumpWidget(
      ChangeNotifierProvider<KatalogProvider>.value(
        value: provider,
        child: const MaterialApp(home: KatalogPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.search_rounded));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'sauvage');
    await tester.pump();
    // Debounce 350 ms belum lewat: daftar belum tersaring.
    expect(find.text('Tobacco Vanille'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('Sauvage'), findsOneWidget);
    expect(find.text('Tobacco Vanille'), findsNothing);
  });
}
