import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sillage_3016/models/parfum.dart';

void main() {
  group('Parfum.fromJson', () {
    // Contoh persis item pertama api/parfum.json di parfum-api.
    const contohJson = '''
    {
      "id": 1,
      "nama": "Tobacco Vanille",
      "brand": "Tom Ford",
      "kategori_aroma": "Oriental",
      "konsentrasi": "EDP",
      "gender": "Unisex",
      "ukuran_ml": 50,
      "harga_contoh_rupiah": 4200000,
      "stok": 8,
      "rating_contoh": 4.8,
      "top_notes": "daun tembakau, rempah",
      "middle_notes": "vanilla, kakao",
      "base_notes": "kayu, buah kering",
      "deskripsi": "Hangat dan mewah, cocok untuk malam hari dan acara formal.",
      "foto": "https://images.unsplash.com/photo-1541643600914-78b084683601?w=800&q=80&auto=format&fit=crop"
    }
    ''';

    test('memetakan semua field API ke model', () {
      final parfum =
          Parfum.fromJson(jsonDecode(contohJson) as Map<String, dynamic>);

      expect(parfum.id, 1);
      expect(parfum.nama, 'Tobacco Vanille');
      expect(parfum.brand, 'Tom Ford');
      expect(parfum.kategoriAroma, 'Oriental');
      expect(parfum.konsentrasi, 'EDP');
      expect(parfum.gender, 'Unisex');
      expect(parfum.ukuranMl, 50);
      expect(parfum.hargaContohRupiah, 4200000);
      expect(parfum.stok, 8);
      expect(parfum.ratingContoh, 4.8);
      expect(parfum.topNotes, 'daun tembakau, rempah');
      expect(parfum.middleNotes, 'vanilla, kakao');
      expect(parfum.baseNotes, 'kayu, buah kering');
      expect(parfum.deskripsi, contains('Hangat dan mewah'));
      expect(parfum.foto, startsWith('https://images.unsplash.com/'));
    });

    test('ringkasan dan format harga untuk daftar katalog', () {
      final parfum =
          Parfum.fromJson(jsonDecode(contohJson) as Map<String, dynamic>);

      expect(parfum.ringkasan, 'Tom Ford • EDP • ★ 4.8');
      expect(parfum.hargaFormatted, 'Rp4.200.000');
    });

    test('rating bulat dari JSON tetap terbaca sebagai double', () {
      final parfum = Parfum.fromJson(const <String, dynamic>{
        'id': 99,
        'nama': 'Uji',
        'rating_contoh': 5,
        'harga_contoh_rupiah': 75000,
      });

      expect(parfum.ratingContoh, 5.0);
      expect(parfum.hargaFormatted, 'Rp75.000');
      // Field yang tidak ada di JSON tidak membuat parsing gagal.
      expect(parfum.brand, '');
      expect(parfum.stok, 0);
    });

    test('toJson mengembalikan field API yang sama (round-trip)', () {
      final asal =
          Parfum.fromJson(jsonDecode(contohJson) as Map<String, dynamic>);
      final kembali = Parfum.fromJson(asal.toJson());

      expect(kembali, asal);
      expect(asal.toJson()['harga_contoh_rupiah'], 4200000);
      expect(asal.toJson()['rating_contoh'], 4.8);
    });
  });
}
