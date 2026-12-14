import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sillage_3016/main.dart';
import 'package:sillage_3016/models/parfum.dart';
import 'package:sillage_3016/providers/katalog_provider.dart';
import 'package:sillage_3016/services/parfum_service.dart';

import 'helpers/fake_auth_service.dart';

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

class _GagalService extends ParfumService {
  @override
  Future<List<Parfum>> fetchKatalog() async {
    throw const ParfumServiceException('Server katalog menjawab 500.');
  }
}

void main() {
  final contoh = [
    _parfum(1, 'Tobacco Vanille', 'Tom Ford'),
    _parfum(3, 'Sauvage', 'Dior'),
  ];

  group('KatalogProvider', () {
    test('muat mengisi katalog dan status menjadi siap', () async {
      final provider = KatalogProvider(service: _FakeService(contoh));

      await provider.muat();

      expect(provider.status, KatalogStatus.siap);
      expect(provider.tampil, hasLength(2));
    });

    test('kegagalan API menjadi status gagal dengan pesan', () async {
      final provider = KatalogProvider(service: _GagalService());

      await provider.muat();

      expect(provider.status, KatalogStatus.gagal);
      expect(provider.errorMessage, contains('500'));
    });

    test('pencarian menyaring nama dan brand, favorit bisa di-toggle',
        () async {
      final provider = KatalogProvider(service: _FakeService(contoh));
      await provider.muat();

      provider.setQuery('dior');
      expect(provider.tampil.single.nama, 'Sauvage');

      provider.setQuery('');
      provider.toggleFavorit(contoh.first);
      expect(provider.isFavorit(contoh.first), isTrue);
      expect(provider.jumlahFavorit, 1);
      provider.toggleFavorit(contoh.first);
      expect(provider.jumlahFavorit, 0);
    });
  });

  testWidgets('login valid membuka katalog list dari provider', (tester) async {
    await tester.pumpWidget(
      SillageApp(
        katalogProvider: KatalogProvider(service: _FakeService(contoh)),
        authService: FakeAuthService(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'dhani@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'Rahasia123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Katalog Parfum'), findsOneWidget);
    expect(find.text('Tobacco Vanille'), findsOneWidget);
    expect(find.text('Tom Ford • EDP • ★ 4.8'), findsOneWidget);
    expect(find.text('Sauvage'), findsOneWidget);
    expect(find.byIcon(Icons.add_rounded), findsOneWidget);
    expect(
      find.text('2411533016 • Abdullah Al Ramadhani'),
      findsOneWidget,
    );

    // Toggle grid/list dan pencarian bekerja dari app bar.
    await tester.tap(find.byIcon(Icons.grid_view_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsOneWidget);

    await tester.tap(find.byIcon(Icons.search_rounded));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'sauvage');
    // Pencarian memakai debounce 350 ms.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('Sauvage'), findsOneWidget);
    expect(find.text('Tobacco Vanille'), findsNothing);
  });

  testWidgets('error state katalog menampilkan pesan dan tombol coba lagi',
      (tester) async {
    await tester.pumpWidget(
      SillageApp(
        katalogProvider: KatalogProvider(service: _GagalService()),
        authService: FakeAuthService(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'dhani@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'Rahasia123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Server katalog menjawab 500.'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Coba Lagi'), findsOneWidget);
  });
}
