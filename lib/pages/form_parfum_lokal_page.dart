import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/parfum.dart';
import '../providers/katalog_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/identity_footer.dart';

/// Form tambah/ubah parfum lokal buatan pengguna.
///
/// Tanpa [parfum] form ini menambah parfum lokal baru; dengan [parfum]
/// form mengubah parfum lokal yang sudah ada. Hasil simpan dikembalikan
/// ke halaman pemanggil lewat `Navigator.pop` sebagai [Parfum]
/// tersimpan, dan datanya langsung menyatu di katalog.
class FormParfumLokalPage extends StatefulWidget {
  const FormParfumLokalPage({super.key, this.parfum});

  /// Parfum lokal yang diubah, atau null untuk menambah baru.
  final Parfum? parfum;

  static const List<String> daftarKategori = [
    'Aquatic',
    'Aromatic',
    'Citrus',
    'Floral',
    'Fruity',
    'Gourmand',
    'Oriental',
    'Woody',
  ];

  static const List<String> daftarKonsentrasi = [
    'Cologne',
    'EDT',
    'EDP',
    'Extrait de Parfum',
  ];

  static const List<String> daftarGender = ['Pria', 'Wanita', 'Unisex'];

  @override
  State<FormParfumLokalPage> createState() => _FormParfumLokalPageState();
}

class _FormParfumLokalPageState extends State<FormParfumLokalPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _brand;
  late final TextEditingController _ukuranMl;
  late final TextEditingController _harga;
  late final TextEditingController _stok;
  late final TextEditingController _rating;
  late final TextEditingController _topNotes;
  late final TextEditingController _middleNotes;
  late final TextEditingController _baseNotes;
  late final TextEditingController _deskripsi;
  late final TextEditingController _foto;
  late String _kategori;
  late String _konsentrasi;
  late String _gender;
  bool _menyimpan = false;

  bool get _modeUbah => widget.parfum != null;

  @override
  void initState() {
    super.initState();
    final parfum = widget.parfum;
    _nama = TextEditingController(text: parfum?.nama ?? '');
    _brand = TextEditingController(text: parfum?.brand ?? '');
    _ukuranMl = TextEditingController(text: '${parfum?.ukuranMl ?? 50}');
    _harga = TextEditingController(text: '${parfum?.hargaContohRupiah ?? 0}');
    _stok = TextEditingController(text: '${parfum?.stok ?? 0}');
    _rating = TextEditingController(
      text: (parfum?.ratingContoh ?? 0).toStringAsFixed(1),
    );
    _topNotes = TextEditingController(text: parfum?.topNotes ?? '');
    _middleNotes = TextEditingController(text: parfum?.middleNotes ?? '');
    _baseNotes = TextEditingController(text: parfum?.baseNotes ?? '');
    _deskripsi = TextEditingController(text: parfum?.deskripsi ?? '');
    _foto = TextEditingController(text: parfum?.foto ?? '');
    _kategori = _pilihanAwal(
      FormParfumLokalPage.daftarKategori,
      parfum?.kategoriAroma,
    );
    _konsentrasi = _pilihanAwal(
      FormParfumLokalPage.daftarKonsentrasi,
      parfum?.konsentrasi,
    );
    _gender = _pilihanAwal(
      FormParfumLokalPage.daftarGender,
      parfum?.gender,
    );
  }

  String _pilihanAwal(List<String> daftar, String? nilai) {
    return nilai != null && daftar.contains(nilai) ? nilai : daftar.first;
  }

  @override
  void dispose() {
    for (final controller in [
      _nama,
      _brand,
      _ukuranMl,
      _harga,
      _stok,
      _rating,
      _topNotes,
      _middleNotes,
      _baseNotes,
      _deskripsi,
      _foto,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _wajib(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label tidak boleh kosong';
    }
    return null;
  }

  String? _angka(String? value, String label, {bool bolehNol = true}) {
    final angka = int.tryParse((value ?? '').trim());
    if (angka == null) return '$label harus berupa angka';
    if (angka < 0 || (!bolehNol && angka == 0)) {
      return bolehNol
          ? '$label tidak boleh negatif'
          : '$label harus lebih dari 0';
    }
    return null;
  }

  String? _ratingValid(String? value) {
    final rating = double.tryParse((value ?? '').trim().replaceAll(',', '.'));
    if (rating == null) return 'Rating harus berupa angka';
    if (rating < 0 || rating > 5) return 'Rating harus antara 0 dan 5';
    return null;
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    final katalog = context.read<KatalogProvider>();
    final draft = Parfum(
      id: widget.parfum?.id ?? 0,
      nama: _nama.text.trim(),
      brand: _brand.text.trim(),
      kategoriAroma: _kategori,
      konsentrasi: _konsentrasi,
      gender: _gender,
      ukuranMl: int.parse(_ukuranMl.text.trim()),
      hargaContohRupiah: int.parse(_harga.text.trim()),
      stok: int.parse(_stok.text.trim()),
      ratingContoh: double.parse(_rating.text.trim().replaceAll(',', '.')),
      topNotes: _topNotes.text.trim(),
      middleNotes: _middleNotes.text.trim(),
      baseNotes: _baseNotes.text.trim(),
      deskripsi: _deskripsi.text.trim(),
      foto: _foto.text.trim(),
    );
    setState(() => _menyimpan = true);
    try {
      final Parfum tersimpan;
      if (_modeUbah) {
        await katalog.ubahParfumLokal(draft);
        tersimpan = draft;
      } else {
        tersimpan = await katalog.tambahParfumLokal(draft);
      }
      if (!mounted) return;
      Navigator.of(context).pop(tersimpan);
    } on Object {
      if (!mounted) return;
      setState(() => _menyimpan = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Parfum lokal gagal disimpan. Coba lagi.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_modeUbah ? 'Ubah Parfum Lokal' : 'Tambah Parfum Lokal'),
      ),
      body: Column(
        children: [
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Text(
                    'Parfum buatanmu tersimpan di perangkat ini dan '
                    'tampil menyatu di katalog.',
                    style: TextStyle(
                      fontSize: 12,
                      color: context.teksSekunder,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nama,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Nama Parfum',
                      prefixIcon: Icon(Icons.spa_outlined),
                    ),
                    validator: (value) => _wajib(value, 'Nama parfum'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _brand,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Brand',
                      prefixIcon: Icon(Icons.storefront_outlined),
                    ),
                    validator: (value) => _wajib(value, 'Brand'),
                  ),
                  const SizedBox(height: 16),
                  _dropdown(
                    label: 'Kategori Aroma',
                    icon: Icons.category_outlined,
                    value: _kategori,
                    daftar: FormParfumLokalPage.daftarKategori,
                    onChanged: (value) => setState(() => _kategori = value!),
                  ),
                  const SizedBox(height: 16),
                  _dropdown(
                    label: 'Konsentrasi',
                    icon: Icons.water_drop_outlined,
                    value: _konsentrasi,
                    daftar: FormParfumLokalPage.daftarKonsentrasi,
                    onChanged: (value) => setState(() => _konsentrasi = value!),
                  ),
                  const SizedBox(height: 16),
                  _dropdown(
                    label: 'Gender',
                    icon: Icons.person_outline_rounded,
                    value: _gender,
                    daftar: FormParfumLokalPage.daftarGender,
                    onChanged: (value) => setState(() => _gender = value!),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _ukuranMl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Ukuran (ml)',
                          ),
                          validator: (value) =>
                              _angka(value, 'Ukuran', bolehNol: false),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _stok,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Stok',
                          ),
                          validator: (value) => _angka(value, 'Stok'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _harga,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Harga Contoh (Rp)',
                          ),
                          validator: (value) => _angka(value, 'Harga'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _rating,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Rating Contoh (0-5)',
                          ),
                          validator: _ratingValid,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _topNotes,
                    decoration: const InputDecoration(
                      labelText: 'Top Notes',
                      hintText: 'mis. bergamot, lada hitam',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _middleNotes,
                    decoration: const InputDecoration(
                      labelText: 'Middle Notes',
                      hintText: 'mis. lavender, geranium',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _baseNotes,
                    decoration: const InputDecoration(
                      labelText: 'Base Notes',
                      hintText: 'mis. kayu cedar, musk',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _deskripsi,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Deskripsi',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _foto,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'URL Foto (boleh kosong)',
                      prefixIcon: Icon(Icons.image_outlined),
                    ),
                  ),
                  const SizedBox(height: 28),
                  FilledButton.icon(
                    onPressed: _menyimpan ? null : _simpan,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(
                      _modeUbah ? 'Simpan Perubahan' : 'Simpan Parfum Lokal',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const IdentityFooter(),
        ],
      ),
    );
  }

  Widget _dropdown({
    required String label,
    required IconData icon,
    required String value,
    required List<String> daftar,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
      items: [
        for (final item in daftar)
          DropdownMenuItem<String>(value: item, child: Text(item)),
      ],
      onChanged: onChanged,
    );
  }
}
