import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/parfum.dart';

/// Kesalahan saat mengambil katalog dari API, dengan pesan yang aman
/// ditampilkan ke pengguna (tanpa detail teknis mentah).
class ParfumServiceException implements Exception {
  const ParfumServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Service HTTP katalog parfum.
///
/// Data dibaca dari API buatan sendiri yang di-host di GitHub
/// (`Dhani-18/parfum-api`): berkas `api/parfum.json` berisi daftar
/// 25 parfum dan dibuka langsung sebagai JSON mentah lewat link raw,
/// sesuai ketentuan link API proyek akhir.
class ParfumService {
  ParfumService({http.Client? client}) : _client = client ?? http.Client();

  static const String katalogUrl =
      'https://raw.githubusercontent.com/Dhani-18/parfum-api/main/api/parfum.json';

  final http.Client _client;

  /// Mengambil seluruh katalog parfum dari API.
  ///
  /// Melempar [ParfumServiceException] bila server menjawab bukan 200,
  /// isi respons bukan daftar JSON, atau koneksi gagal — halaman katalog
  /// menampilkan pesan itu sebagai error state dengan tombol coba lagi.
  Future<List<Parfum>> fetchKatalog() async {
    final http.Response response;
    try {
      response = await _client
          .get(Uri.parse(katalogUrl))
          .timeout(const Duration(seconds: 20));
    } on Exception {
      throw const ParfumServiceException(
        'Tidak bisa terhubung ke server katalog. '
        'Periksa koneksi internet lalu coba lagi.',
      );
    }

    if (response.statusCode != 200) {
      throw ParfumServiceException(
        'Server katalog menjawab ${response.statusCode}. Coba lagi nanti.',
      );
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const ParfumServiceException(
        'Data katalog dari server tidak terbaca. Coba lagi nanti.',
      );
    }

    if (decoded is! List) {
      throw const ParfumServiceException(
        'Format data katalog tidak sesuai. Coba lagi nanti.',
      );
    }

    return decoded
        .whereType<Map<String, dynamic>>()
        .map(Parfum.fromJson)
        .toList(growable: false);
  }
}
