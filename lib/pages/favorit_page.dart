import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/parfum.dart';
import '../providers/katalog_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/identity_footer.dart';
import '../widgets/parfum_image.dart';
import 'detail_parfum_page.dart';

/// Halaman parfum favorit.
///
/// State favorit berasal dari [KatalogProvider] yang sama dengan katalog
/// dan detail, jadi menandai/menghapus di satu halaman langsung terlihat
/// di halaman lain. Favorit disimpan permanen di SQLite (tabel
/// `favorit`), jadi daftar ini tetap terisi setelah aplikasi ditutup
/// dan dibuka lagi. Item bisa digeser untuk menghapus (swipe-to-delete,
/// [Dismissible]) dengan tombol Urungkan, atau ditekan lama untuk menu
/// lihat detail / hapus dari favorit. Ketuk item membuka detail dengan
/// animasi Hero foto yang sama seperti dari katalog.
class FavoritPage extends StatelessWidget {
  const FavoritPage({super.key});

  void _bukaDetail(BuildContext context, Parfum parfum) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetailParfumPage(parfum: parfum),
      ),
    );
  }

  void _hapusDenganUrungkan(BuildContext context, Parfum parfum) {
    final katalog = context.read<KatalogProvider>();
    katalog.hapusFavorit(parfum);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${parfum.nama} dihapus dari favorit'),
          action: SnackBarAction(
            label: 'Urungkan',
            onPressed: () => katalog.tambahFavorit(parfum),
          ),
        ),
      );
  }

  Future<void> _menuTekanLama(BuildContext context, Parfum parfum) async {
    final pilihan = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.visibility_outlined),
              title: const Text('Lihat Detail'),
              onTap: () => Navigator.of(sheetContext).pop('detail'),
            ),
            ListTile(
              leading: const Icon(Icons.favorite_border_rounded),
              title: const Text('Hapus dari Favorit'),
              onTap: () => Navigator.of(sheetContext).pop('hapus'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    if (pilihan == 'detail') {
      _bukaDetail(context, parfum);
    } else if (pilihan == 'hapus') {
      _hapusDenganUrungkan(context, parfum);
    }
  }

  @override
  Widget build(BuildContext context) {
    final katalog = context.watch<KatalogProvider>();
    final items = katalog.favoritItems;

    return Scaffold(
      appBar: AppBar(title: const Text('Favorit')),
      body: Column(
        children: [
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.favorite_border_rounded,
                            size: 48,
                            color: context.teksAksen,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Belum ada parfum favorit.\n'
                            'Ketuk ikon hati di katalog atau detail '
                            'untuk menyimpannya di sini.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: context.teksSekunder,
                              fontSize: 13,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final parfum = items[index];
                      return Dismissible(
                        key: ValueKey<int>(parfum.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          decoration: BoxDecoration(
                            color: const Color(0xFFB3261E),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            color: Colors.white,
                          ),
                        ),
                        onDismissed: (_) =>
                            _hapusDenganUrungkan(context, parfum),
                        child: Card(
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => _bukaDetail(context, parfum),
                            onLongPress: () => _menuTekanLama(context, parfum),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Hero(
                                    tag: DetailParfumPage.heroTag(parfum),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: ParfumImage(
                                        url: parfum.foto,
                                        width: 72,
                                        height: 72,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          parfum.nama,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: context.teksUtama,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          parfum.ringkasan,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: context.teksSekunder,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          '${parfum.hargaFormatted} • '
                                          '${parfum.ukuranMl} ml',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: context.teksAksen,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.favorite_rounded,
                                    color: AppTheme.gold,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          const IdentityFooter(),
        ],
      ),
    );
  }
}
