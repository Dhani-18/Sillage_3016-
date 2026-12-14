/// Model satu parfum di katalog Sillage 3016.
///
/// Field mengikuti persis API buatan sendiri (`parfum-api`, berkas
/// `api/parfum.json`): harga dan rating diberi nama jujur
/// `harga_contoh_rupiah` dan `rating_contoh` karena keduanya data contoh
/// untuk katalog, bukan harga/rating resmi dari brand.
class Parfum {
  const Parfum({
    required this.id,
    required this.nama,
    required this.brand,
    required this.kategoriAroma,
    required this.konsentrasi,
    required this.gender,
    required this.ukuranMl,
    required this.hargaContohRupiah,
    required this.stok,
    required this.ratingContoh,
    required this.topNotes,
    required this.middleNotes,
    required this.baseNotes,
    required this.deskripsi,
    required this.foto,
  });

  factory Parfum.fromJson(Map<String, dynamic> json) {
    return Parfum(
      id: _asInt(json['id']),
      nama: _asString(json['nama']),
      brand: _asString(json['brand']),
      kategoriAroma: _asString(json['kategori_aroma']),
      konsentrasi: _asString(json['konsentrasi']),
      gender: _asString(json['gender']),
      ukuranMl: _asInt(json['ukuran_ml']),
      hargaContohRupiah: _asInt(json['harga_contoh_rupiah']),
      stok: _asInt(json['stok']),
      ratingContoh: _asDouble(json['rating_contoh']),
      topNotes: _asString(json['top_notes']),
      middleNotes: _asString(json['middle_notes']),
      baseNotes: _asString(json['base_notes']),
      deskripsi: _asString(json['deskripsi']),
      foto: _asString(json['foto']),
    );
  }

  /// Id parfum lokal (buatan pengguna, tersimpan di SQLite) diberi
  /// offset ini dari id barisnya supaya tidak bertabrakan dengan id
  /// parfum dari API (1-25).
  static const int idLokalOffset = 1000000;

  final int id;

  /// Apakah parfum ini buatan pengguna (lokal), bukan dari API.
  bool get isLokal => id >= idLokalOffset;
  final String nama;
  final String brand;
  final String kategoriAroma;
  final String konsentrasi;
  final String gender;
  final int ukuranMl;
  final int hargaContohRupiah;
  final int stok;
  final double ratingContoh;
  final String topNotes;
  final String middleNotes;
  final String baseNotes;
  final String deskripsi;
  final String foto;

  /// Baris ringkas di bawah nama pada daftar katalog,
  /// pola ResepKu: `brand • konsentrasi • rating`.
  String get ringkasan =>
      '$brand • $konsentrasi • ★ ${ratingContoh.toStringAsFixed(1)}';

  /// Harga contoh dalam format rupiah, mis. `Rp4.200.000`.
  String get hargaFormatted {
    final digits = hargaContohRupiah.toString();
    final buffer = StringBuffer('Rp');
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'nama': nama,
      'brand': brand,
      'kategori_aroma': kategoriAroma,
      'konsentrasi': konsentrasi,
      'gender': gender,
      'ukuran_ml': ukuranMl,
      'harga_contoh_rupiah': hargaContohRupiah,
      'stok': stok,
      'rating_contoh': ratingContoh,
      'top_notes': topNotes,
      'middle_notes': middleNotes,
      'base_notes': baseNotes,
      'deskripsi': deskripsi,
      'foto': foto,
    };
  }

  Parfum copyWith({
    int? id,
    String? nama,
    String? brand,
    String? kategoriAroma,
    String? konsentrasi,
    String? gender,
    int? ukuranMl,
    int? hargaContohRupiah,
    int? stok,
    double? ratingContoh,
    String? topNotes,
    String? middleNotes,
    String? baseNotes,
    String? deskripsi,
    String? foto,
  }) {
    return Parfum(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      brand: brand ?? this.brand,
      kategoriAroma: kategoriAroma ?? this.kategoriAroma,
      konsentrasi: konsentrasi ?? this.konsentrasi,
      gender: gender ?? this.gender,
      ukuranMl: ukuranMl ?? this.ukuranMl,
      hargaContohRupiah: hargaContohRupiah ?? this.hargaContohRupiah,
      stok: stok ?? this.stok,
      ratingContoh: ratingContoh ?? this.ratingContoh,
      topNotes: topNotes ?? this.topNotes,
      middleNotes: middleNotes ?? this.middleNotes,
      baseNotes: baseNotes ?? this.baseNotes,
      deskripsi: deskripsi ?? this.deskripsi,
      foto: foto ?? this.foto,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Parfum &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          nama == other.nama &&
          brand == other.brand &&
          kategoriAroma == other.kategoriAroma &&
          konsentrasi == other.konsentrasi &&
          gender == other.gender &&
          ukuranMl == other.ukuranMl &&
          hargaContohRupiah == other.hargaContohRupiah &&
          stok == other.stok &&
          ratingContoh == other.ratingContoh &&
          topNotes == other.topNotes &&
          middleNotes == other.middleNotes &&
          baseNotes == other.baseNotes &&
          deskripsi == other.deskripsi &&
          foto == other.foto;

  @override
  int get hashCode => Object.hash(
        id,
        nama,
        brand,
        kategoriAroma,
        konsentrasi,
        gender,
        ukuranMl,
        hargaContohRupiah,
        stok,
        ratingContoh,
        topNotes,
        middleNotes,
        baseNotes,
        deskripsi,
        foto,
      );

  @override
  String toString() => 'Parfum(id: $id, nama: $nama, brand: $brand)';

  static String _asString(Object? value) => value?.toString() ?? '';

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _asDouble(Object? value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}
