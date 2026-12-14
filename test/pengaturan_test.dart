import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sillage_3016/models/parfum.dart';
import 'package:sillage_3016/pages/pengaturan_page.dart';
import 'package:sillage_3016/providers/katalog_provider.dart';
import 'package:sillage_3016/providers/pengaturan_provider.dart';
import 'package:sillage_3016/services/local_database.dart';
import 'package:sillage_3016/services/auth_service.dart';
import 'package:sillage_3016/services/parfum_service.dart';
import 'package:sillage_3016/theme/app_theme.dart';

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

  test('mode gelap tersimpan di shared_preferences', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final pengaturan = PengaturanProvider();
    await pumpEventQueue();
    expect(pengaturan.modeGelap, isFalse);
    expect(pengaturan.themeMode, ThemeMode.light);

    await pengaturan.setModeGelap(true);
    expect(pengaturan.themeMode, ThemeMode.dark);

    // Provider baru membaca pilihan yang sama = aplikasi dibuka lagi.
    final dibukaLagi = PengaturanProvider();
    await pumpEventQueue();
    expect(dibukaLagi.modeGelap, isTrue);
  });

  test('tampilan grid tersimpan di shared_preferences', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final katalog = KatalogProvider(
      service: _FakeService(contoh),
      favoritStore: _FakeFavoritStore(),
    );
    await katalog.muat();
    expect(katalog.gridView, isFalse);

    await katalog.setGridView(true);

    final dibukaLagi = KatalogProvider(
      service: _FakeService(contoh),
      favoritStore: _FakeFavoritStore(),
    );
    await dibukaLagi.muat();
    await pumpEventQueue();
    expect(dibukaLagi.gridView, isTrue);
  });

  testWidgets('halaman pengaturan: mode gelap, hapus semua favorit, dan keluar',
      (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final katalog = KatalogProvider(
      service: _FakeService(contoh),
      favoritStore: _FakeFavoritStore(),
    );
    await katalog.muat();
    await katalog.tambahFavorit(contoh.first);
    await katalog.tambahFavorit(contoh.last);
    final pengaturan = PengaturanProvider();
    await tester.pump();

    final auth = FakeAuthService(
      penggunaAwal: FakeAuthService.penggunaContoh,
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<KatalogProvider>.value(value: katalog),
          ChangeNotifierProvider<PengaturanProvider>.value(
            value: pengaturan,
          ),
          Provider<AuthService>.value(value: auth),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          home: const PengaturanPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pengaturan'), findsOneWidget);
    expect(find.text('Dhani Uji'), findsOneWidget);
    expect(find.text('dhani@example.com'), findsWidgets);
    expect(find.text('Mode Gelap'), findsOneWidget);
    expect(find.text('Tampilan Grid'), findsOneWidget);
    expect(find.text('Hapus Semua Favorit'), findsOneWidget);
    expect(find.text('Informasi Akun'), findsOneWidget);
    expect(find.text('Keluar'), findsOneWidget);

    // Sakelar pertama adalah mode gelap.
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(pengaturan.modeGelap, isTrue);

    // Hapus semua favorit lewat dialog konfirmasi.
    await tester.tap(find.text('Hapus Semua Favorit'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus semua favorit?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Hapus Semua'));
    await tester.pumpAndSettle();
    expect(katalog.jumlahFavorit, 0);
    expect(find.text('Semua favorit telah dihapus'), findsOneWidget);

    // Keluar kembali ke halaman masuk.
    await tester.ensureVisible(find.text('Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    expect(find.text('Keluar dari Sillage?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Keluar'));
    await tester.pumpAndSettle();
    expect(find.text('Masuk ke Sillage'), findsOneWidget);
    expect(auth.jumlahKeluar, 1);
    expect(auth.currentUser, isNull);
  });
}
