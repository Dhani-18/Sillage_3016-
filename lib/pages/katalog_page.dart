import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/parfum.dart';
import '../providers/katalog_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/parfum_image.dart';
import '../widgets/sillage_logo.dart';
import 'detail_parfum_page.dart';
import 'form_parfum_lokal_page.dart';
import 'favorit_page.dart';
import 'pengaturan_page.dart';

/// Halaman katalog parfum mengikuti struktur ResepKu: app bar berisi
/// logo + cari + toggle grid/list + favorit + pengaturan, daftar item
/// foto network + nama + brand • konsentrasi • rating + ikon hati,
/// tombol melayang "+", dan footer identitas navy.
class KatalogPage extends StatefulWidget {
  const KatalogPage({super.key});

  @override
  State<KatalogPage> createState() => _KatalogPageState();
}

class _KatalogPageState extends State<KatalogPage> {
  bool _searchOpen = false;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<KatalogProvider>().muat();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _bukaDetail(Parfum parfum) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetailParfumPage(parfum: parfum),
      ),
    );
  }

  Future<void> _tambahParfumLokal() async {
    final tersimpan = await Navigator.of(context).push<Parfum>(
      MaterialPageRoute<Parfum>(
        builder: (_) => const FormParfumLokalPage(),
      ),
    );
    if (tersimpan == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${tersimpan.nama} ditambahkan ke katalog lokal'),
      ),
    );
  }

  Widget _badgeLokal() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: AppTheme.gold,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'Lokal',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: AppTheme.navyDark,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final katalog = context.watch<KatalogProvider>();

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 12),
          child: Center(child: SillageLogo(size: 36)),
        ),
        title: const Text('Katalog Parfum'),
        actions: [
          IconButton(
            tooltip: 'Cari parfum',
            icon: Icon(
              _searchOpen ? Icons.close_rounded : Icons.search_rounded,
            ),
            onPressed: () {
              setState(() => _searchOpen = !_searchOpen);
              if (!_searchOpen) {
                _searchController.clear();
                katalog.setQuery('');
              }
            },
          ),
          IconButton(
            tooltip: katalog.gridView ? 'Tampilan list' : 'Tampilan grid',
            icon: Icon(
              katalog.gridView
                  ? Icons.view_list_rounded
                  : Icons.grid_view_rounded,
            ),
            onPressed: katalog.toggleTampilan,
          ),
          IconButton(
            tooltip: 'Favorit',
            icon: Badge(
              isLabelVisible: katalog.jumlahFavorit > 0,
              label: Text('${katalog.jumlahFavorit}'),
              child: const Icon(Icons.favorite_border_rounded),
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const FavoritPage(),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Pengaturan',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const PengaturanPage(),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 44),
        child: FloatingActionButton(
          tooltip: 'Tambah parfum lokal',
          onPressed: _tambahParfumLokal,
          child: const Icon(Icons.add_rounded),
        ),
      ),
      body: Column(
        children: [
          if (_searchOpen)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                controller: _searchController,
                autofocus: true,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  hintText: 'Cari nama atau brand parfum…',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
                onChanged: katalog.setQueryDebounced,
              ),
            ),
          if (katalog.status == KatalogStatus.siap) _filterBar(katalog),
          Expanded(child: _body(katalog)),
        ],
      ),
    );
  }

  /// Satu tombol Filter di bawah app bar supaya bagian atas tidak
  /// ramai. Ketuk tombolnya untuk membuka pilihan kategori aroma
  /// dan gender; filter yang aktif ditampilkan sebagai ringkasan
  /// di samping tombol.
  Widget _filterBar(KatalogProvider katalog) {
    final aktif = <String>[
      if (katalog.kategoriTerpilih != null) katalog.kategoriTerpilih!,
      if (katalog.genderTerpilih != null) katalog.genderTerpilih!,
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Row(
        children: [
          OutlinedButton.icon(
            onPressed: () => _bukaFilter(katalog),
            icon: const Icon(Icons.tune_rounded, size: 18),
            label: Text(
              aktif.isEmpty ? 'Filter' : 'Filter (${aktif.length})',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              aktif.isEmpty ? 'Semua parfum' : aktif.join(' \u2022 '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                color: context.teksSekunder,
              ),
            ),
          ),
          if (aktif.isNotEmpty)
            TextButton(
              onPressed: katalog.resetFilter,
              child: const Text('Reset'),
            ),
        ],
      ),
    );
  }

  /// Lembar bawah berisi pilihan filter kategori aroma dan gender.
  /// Chip "Semua" mengosongkan filter pada kelompoknya.
  Future<void> _bukaFilter(KatalogProvider katalog) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final provider = sheetContext.watch<KatalogProvider>();
        return SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Filter Parfum',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: sheetContext.teksUtama,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _grupFilter(
                    sheetContext,
                    label: 'Kategori Aroma',
                    pilihan: provider.daftarKategori,
                    terpilih: provider.kategoriTerpilih,
                    onPilih: provider.setKategori,
                  ),
                  const SizedBox(height: 16),
                  _grupFilter(
                    sheetContext,
                    label: 'Gender',
                    pilihan: provider.daftarGender,
                    terpilih: provider.genderTerpilih,
                    onPilih: provider.setGender,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: provider.resetFilter,
                          child: const Text('Reset'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => Navigator.of(sheetContext).pop(),
                          child: const Text('Selesai'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _grupFilter(
    BuildContext sheetContext, {
    required String label,
    required List<String> pilihan,
    required String? terpilih,
    required ValueChanged<String?> onPilih,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: sheetContext.teksAksen,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Semua'),
              selected: terpilih == null,
              onSelected: (_) => onPilih(null),
            ),
            for (final item in pilihan)
              ChoiceChip(
                label: Text(item),
                selected: terpilih == item,
                onSelected: (selected) => onPilih(selected ? item : null),
              ),
          ],
        ),
      ],
    );
  }

  Widget _body(KatalogProvider katalog) {
    switch (katalog.status) {
      case KatalogStatus.awal:
      case KatalogStatus.memuat:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: context.teksHarga),
              const SizedBox(height: 16),
              Text(
                'Memuat katalog parfum…',
                style: TextStyle(color: context.teksSekunder, fontSize: 13),
              ),
            ],
          ),
        );
      case KatalogStatus.gagal:
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.cloud_off_outlined,
                  size: 48,
                  color: context.teksAksen,
                ),
                const SizedBox(height: 16),
                Text(
                  katalog.errorMessage ?? 'Katalog gagal dimuat.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.teksSekunder, fontSize: 13),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => katalog.muat(paksa: true),
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        );
      case KatalogStatus.siap:
        final items = katalog.tampil;
        if (items.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 48,
                    color: context.teksAksen,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Tidak ada parfum yang cocok dengan '
                    'pencarian dan filtermu.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.teksSekunder, fontSize: 13),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () {
                      _searchController.clear();
                      katalog.resetFilter();
                    },
                    child: const Text('Reset Filter'),
                  ),
                ],
              ),
            ),
          );
        }
        return RefreshIndicator(
          color: context.teksHarga,
          onRefresh: () => katalog.muat(paksa: true),
          child:
              katalog.gridView ? _grid(katalog, items) : _list(katalog, items),
        );
    }
  }

  Widget _list(KatalogProvider katalog, List<Parfum> items) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final parfum = items[index];
        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _bukaDetail(parfum),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Hero(
                    tag: DetailParfumPage.heroTag(parfum),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child:
                          ParfumImage(url: parfum.foto, width: 72, height: 72),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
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
                        Row(
                          children: [
                            Text(
                              '${parfum.hargaFormatted} • '
                              '${parfum.ukuranMl} ml',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: context.teksAksen,
                              ),
                            ),
                            if (parfum.isLokal) ...[
                              const SizedBox(width: 8),
                              _badgeLokal(),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: katalog.isFavorit(parfum)
                        ? 'Hapus dari favorit'
                        : 'Tandai favorit',
                    icon: Icon(
                      katalog.isFavorit(parfum)
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: katalog.isFavorit(parfum)
                          ? AppTheme.gold
                          : context.teksSekunder,
                    ),
                    onPressed: () => katalog.toggleFavorit(parfum),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _grid(KatalogProvider katalog, List<Parfum> items) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.72,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final parfum = items[index];
        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _bukaDetail(parfum),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: DetailParfumPage.heroTag(parfum),
                        child: ParfumImage(url: parfum.foto),
                      ),
                      if (parfum.isLokal)
                        Positioned(top: 8, left: 8, child: _badgeLokal()),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: IconButton(
                          tooltip: katalog.isFavorit(parfum)
                              ? 'Hapus dari favorit'
                              : 'Tandai favorit',
                          icon: Icon(
                            katalog.isFavorit(parfum)
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: katalog.isFavorit(parfum)
                                ? AppTheme.gold
                                : Colors.white,
                            shadows: const [
                              Shadow(color: Colors.black45, blurRadius: 6),
                            ],
                          ),
                          onPressed: () => katalog.toggleFavorit(parfum),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        parfum.nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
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
                          fontSize: 11,
                          color: context.teksSekunder,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
