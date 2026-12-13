import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sillage_3016/models/parfum.dart';
import 'package:sillage_3016/pages/detail_parfum_page.dart';
import 'package:sillage_3016/providers/katalog_provider.dart';
import 'package:sillage_3016/services/parfum_service.dart';

const _parfum = Parfum(
  id: 1,
  nama: 'Tobacco Vanille',
  brand: 'Tom Ford',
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

class _FakeService extends ParfumService {
  @override
  Future<List<Parfum>> fetchKatalog() async => const [_parfum];
}

void main() {
  testWidgets(
    'detail menampilkan notes, AnimatedSwitcher ukuran, dan tombol favorit',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final provider = KatalogProvider(service: _FakeService());
      await provider.muat();

      await tester.pumpWidget(
        ChangeNotifierProvider<KatalogProvider>.value(
          value: provider,
          child: const MaterialApp(
            home: DetailParfumPage(parfum: _parfum),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tobacco Vanille'), findsOneWidget);
      expect(find.text('Tom Ford'), findsOneWidget);
      expect(find.byType(Hero), findsOneWidget);
      expect(
        find.ancestor(
          of: find.text('Rp4.200.000 • 50 ml'),
          matching: find.byType(AnimatedSwitcher),
        ),
        findsOneWidget,
      );
      expect(find.text('Rp4.200.000 • 50 ml'), findsOneWidget);
      expect(find.text('Stok 8'), findsOneWidget);

      // Pilihan ukuran mengganti harga lewat AnimatedSwitcher.
      await tester.tap(find.widgetWithText(ChoiceChip, '100 ml'));
      await tester.pumpAndSettle();
      expect(find.text('Rp8.400.000 • 100 ml'), findsOneWidget);

      // Notes dan deskripsi ada di bawah, gulir untuk melihatnya.
      await tester.scrollUntilVisible(find.text('Base Notes'), 200);
      expect(find.text('Top Notes'), findsOneWidget);
      expect(find.text('daun tembakau, rempah'), findsOneWidget);
      expect(find.text('Middle Notes'), findsOneWidget);
      expect(find.text('vanilla, kakao'), findsOneWidget);
      expect(find.text('kayu, buah kering'), findsOneWidget);
      expect(find.text('Hangat dan mewah.'), findsOneWidget);

      // Tombol favorit mengubah state Provider yang sama.
      await tester.scrollUntilVisible(
        find.text('Simpan ke Favorit'),
        200,
      );
      await tester.tap(find.text('Simpan ke Favorit'));
      await tester.pumpAndSettle();
      expect(provider.isFavorit(_parfum), isTrue);
      expect(find.text('Hapus dari Favorit'), findsOneWidget);
    },
  );
}
