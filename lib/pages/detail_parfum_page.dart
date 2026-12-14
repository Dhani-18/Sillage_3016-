import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/parfum.dart';
import '../providers/katalog_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/identity_footer.dart';
import '../widgets/parfum_image.dart';

/// Halaman detail satu parfum.
///
/// Data parfum diteruskan lewat constructor dari halaman katalog
/// (passing data antar halaman). Foto memakai [Hero] dengan tag yang
/// sama seperti di katalog sehingga foto terbang dari daftar ke detail,
/// dan pilihan ukuran ml memakai [AnimatedSwitcher] sebagai animasi
/// kedua: harga contoh berganti dengan transisi saat ukuran dipilih.
class DetailParfumPage extends StatefulWidget {
  const DetailParfumPage({super.key, required this.parfum});

  final Parfum parfum;

  /// Tag Hero foto parfum, dipakai bersama katalog, favorit, dan detail.
  static String heroTag(Parfum parfum) => 'parfum-foto-${parfum.id}';

  @override
  State<DetailParfumPage> createState() => _DetailParfumPageState();
}

class _DetailParfumPageState extends State<DetailParfumPage> {
  late int _ukuranTerpilih = widget.parfum.ukuranMl;

  /// Pilihan ukuran botol; ukuran asli dari API selalu ikut ditampilkan.
  List<int> get _pilihanUkuran {
    final ukuran = <int>{30, 50, 75, 100, widget.parfum.ukuranMl}.toList()
      ..sort();
    return ukuran;
  }

  /// Harga contoh untuk ukuran terpilih, diskalakan sebanding dari
  /// harga contoh ukuran asli di API.
  int get _hargaTerpilih {
    final parfum = widget.parfum;
    if (parfum.ukuranMl <= 0) return parfum.hargaContohRupiah;
    return (parfum.hargaContohRupiah * _ukuranTerpilih / parfum.ukuranMl)
        .round();
  }

  String get _hargaTerpilihFormatted =>
      widget.parfum.copyWith(hargaContohRupiah: _hargaTerpilih).hargaFormatted;

  @override
  Widget build(BuildContext context) {
    final parfum = widget.parfum;
    final katalog = context.watch<KatalogProvider>();
    final favorit = katalog.isFavorit(parfum);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Parfum'),
        actions: [
          IconButton(
            tooltip: favorit ? 'Hapus dari favorit' : 'Tandai favorit',
            icon: Icon(
              favorit ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: favorit ? AppTheme.gold : null,
            ),
            onPressed: () => katalog.toggleFavorit(parfum),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Hero(
                  tag: DetailParfumPage.heroTag(parfum),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: ParfumImage(
                      url: parfum.foto,
                      height: 300,
                      width: double.infinity,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  parfum.nama,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: context.teksUtama,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  parfum.brand,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: context.teksAksen,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _chip(Icons.spa_outlined, parfum.kategoriAroma),
                    _chip(Icons.water_drop_outlined, parfum.konsentrasi),
                    _chip(Icons.person_outline_rounded, parfum.gender),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: AppTheme.gold,
                      size: 20,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      parfum.ratingContoh.toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: context.teksUtama,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Icon(
                      parfum.stok > 0
                          ? Icons.inventory_2_outlined
                          : Icons.remove_shopping_cart_outlined,
                      color: context.teksAksen,
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      parfum.stok > 0 ? 'Stok ${parfum.stok}' : 'Stok habis',
                      style: TextStyle(
                        fontSize: 14,
                        color: context.teksSekunder,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Pilihan Ukuran',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: context.teksUtama,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final ukuran in _pilihanUkuran)
                      ChoiceChip(
                        label: Text('$ukuran ml'),
                        selected: ukuran == _ukuranTerpilih,
                        onSelected: (_) =>
                            setState(() => _ukuranTerpilih = ukuran),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.25),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: Align(
                    key: ValueKey<int>(_ukuranTerpilih),
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '$_hargaTerpilihFormatted • $_ukuranTerpilih ml',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: context.teksHarga,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Harga contoh untuk katalog, bukan harga resmi brand.',
                  style: TextStyle(fontSize: 11, color: context.teksSekunder),
                ),
                const SizedBox(height: 20),
                Text(
                  'Deskripsi',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: context.teksUtama,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  parfum.deskripsi,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: context.teksSekunder,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Piramida Notes',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: context.teksUtama,
                  ),
                ),
                const SizedBox(height: 10),
                _notes('Top Notes', parfum.topNotes),
                _notes('Middle Notes', parfum.middleNotes),
                _notes('Base Notes', parfum.baseNotes),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => katalog.toggleFavorit(parfum),
                  icon: Icon(
                    favorit
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                  ),
                  label: Text(
                    favorit ? 'Hapus dari Favorit' : 'Simpan ke Favorit',
                  ),
                ),
              ],
            ),
          ),
          const IdentityFooter(),
        ],
      ),
    );
  }

  Widget _chip(IconData icon, String label) {
    final gelap = Theme.of(context).brightness == Brightness.dark;
    return Chip(
      avatar: Icon(icon, size: 16, color: context.teksAksen),
      label: Text(label),
      labelStyle: TextStyle(fontSize: 12, color: context.teksHarga),
      backgroundColor: gelap
          ? AppTheme.navySoft.withOpacity(0.55)
          : AppTheme.creamDark.withOpacity(0.55),
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _notes(String judul, String isi) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.spa_outlined,
              size: 16,
              color: AppTheme.gold,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: context.teksUtama,
                  ),
                ),
                Text(
                  isi,
                  style: TextStyle(
                    fontSize: 13,
                    color: context.teksSekunder,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
