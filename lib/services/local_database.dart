import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/parfum.dart';

/// Kontrak penyimpanan favorit lokal.
///
/// [KatalogProvider] bergantung pada kontrak ini, bukan langsung pada
/// SQLite, supaya pengujian bisa memakai penyimpanan palsu di memori
/// tanpa plugin platform.
abstract class FavoritStore {
  /// Seluruh parfum favorit tersimpan, urut waktu ditambahkan.
  Future<List<Parfum>> muatFavorit();

  /// Menyimpan (atau memperbarui) satu parfum favorit.
  Future<void> simpanFavorit(Parfum parfum);

  /// Menghapus satu parfum favorit berdasarkan id-nya.
  Future<void> hapusFavorit(int parfumId);

  /// Menghapus seluruh parfum favorit tersimpan.
  Future<void> hapusSemuaFavorit();
}

/// Kontrak penyimpanan parfum lokal buatan pengguna (CRUD).
abstract class ParfumLokalStore {
  /// Seluruh parfum lokal tersimpan, terbaru lebih dulu.
  Future<List<Parfum>> muatParfumLokal();

  /// Menambah parfum lokal baru; mengembalikan parfum tersimpan
  /// lengkap dengan id lokalnya.
  Future<Parfum> tambahParfumLokal(Parfum parfum);

  /// Memperbarui parfum lokal yang sudah ada.
  Future<void> ubahParfumLokal(Parfum parfum);

  /// Menghapus parfum lokal berdasarkan id lokalnya.
  Future<void> hapusParfumLokal(int parfumId);
}

/// Basis data lokal Sillage 3016 berbasis SQLite (sqflite).
///
/// Berkas: `sillage_3016.db`, versi skema 2 (versi 1: tabel `favorit`;
/// versi 2 menambah tabel `parfum_lokal` lewat `onUpgrade`, data
/// favorit lama tidak hilang).
///
/// Tabel `favorit` menyimpan salinan lengkap data parfum yang ditandai
/// favorit, bukan hanya id-nya, supaya halaman favorit tetap bisa
/// menampilkan nama, brand, harga, dan foto walaupun katalog dari API
/// belum termuat (misalnya saat tidak ada koneksi):
///
/// | Kolom                | Tipe    | Keterangan                       |
/// |----------------------|---------|----------------------------------|
/// | parfum_id            | INTEGER | PRIMARY KEY, id dari API         |
/// | nama                 | TEXT    | nama parfum                      |
/// | brand                | TEXT    | brand parfum                     |
/// | kategori_aroma       | TEXT    | kategori aroma                   |
/// | konsentrasi          | TEXT    | EDT/EDP/Parfum                   |
/// | gender               | TEXT    | Pria/Wanita/Unisex               |
/// | ukuran_ml            | INTEGER | ukuran botol (ml)                |
/// | harga_contoh_rupiah  | INTEGER | harga contoh katalog             |
/// | stok                 | INTEGER | stok contoh katalog              |
/// | rating_contoh        | REAL    | rating contoh katalog            |
/// | top_notes            | TEXT    | notes pembuka                    |
/// | middle_notes         | TEXT    | notes tengah                     |
/// | base_notes           | TEXT    | notes dasar                      |
/// | deskripsi            | TEXT    | deskripsi parfum                 |
/// | foto                 | TEXT    | URL foto parfum                  |
/// | ditambahkan_pada     | TEXT    | waktu favorit ditambahkan (ISO)  |
///
/// Tabel `parfum_lokal` menyimpan parfum buatan pengguna dengan kolom
/// yang sama seperti `favorit`, tetapi kuncinya `id INTEGER PRIMARY KEY
/// AUTOINCREMENT` dan cap waktunya `dibuat_pada`/`diubah_pada`. Id yang
/// dipakai aplikasi adalah `Parfum.idLokalOffset + id` baris.
class LocalDatabase implements FavoritStore, ParfumLokalStore {
  LocalDatabase();

  static const String namaDatabase = 'sillage_3016.db';
  static const int versiDatabase = 2;
  static const String tabelFavorit = 'favorit';
  static const String tabelParfumLokal = 'parfum_lokal';

  Database? _database;

  Future<Database> get _db async {
    final existing = _database;
    if (existing != null) return existing;
    final folder = await getDatabasesPath();
    final database = await openDatabase(
      p.join(folder, namaDatabase),
      version: versiDatabase,
      onCreate: (db, version) async {
        await _buatTabelFavorit(db);
        await _buatTabelParfumLokal(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _buatTabelParfumLokal(db);
        }
      },
    );
    _database = database;
    return database;
  }

  @override
  Future<List<Parfum>> muatFavorit() async {
    final db = await _db;
    final rows = await db.query(
      tabelFavorit,
      orderBy: 'ditambahkan_pada ASC',
    );
    return rows.map(_parfumDariBaris).toList(growable: false);
  }

  @override
  Future<void> simpanFavorit(Parfum parfum) async {
    final db = await _db;
    await db.insert(
      tabelFavorit,
      <String, Object?>{
        'parfum_id': parfum.id,
        ..._barisParfum(parfum),
        'ditambahkan_pada': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> hapusFavorit(int parfumId) async {
    final db = await _db;
    await db.delete(
      tabelFavorit,
      where: 'parfum_id = ?',
      whereArgs: [parfumId],
    );
  }

  @override
  Future<void> hapusSemuaFavorit() async {
    final db = await _db;
    await db.delete(tabelFavorit);
  }

  static Future<void> _buatTabelFavorit(Database db) async {
    await db.execute('''
      CREATE TABLE $tabelFavorit (
        parfum_id INTEGER PRIMARY KEY,
        nama TEXT NOT NULL,
        brand TEXT NOT NULL,
        kategori_aroma TEXT NOT NULL,
        konsentrasi TEXT NOT NULL,
        gender TEXT NOT NULL,
        ukuran_ml INTEGER NOT NULL,
        harga_contoh_rupiah INTEGER NOT NULL,
        stok INTEGER NOT NULL,
        rating_contoh REAL NOT NULL,
        top_notes TEXT NOT NULL,
        middle_notes TEXT NOT NULL,
        base_notes TEXT NOT NULL,
        deskripsi TEXT NOT NULL,
        foto TEXT NOT NULL,
        ditambahkan_pada TEXT NOT NULL
      )
    ''');
  }

  static Future<void> _buatTabelParfumLokal(Database db) async {
    await db.execute('''
      CREATE TABLE $tabelParfumLokal (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        brand TEXT NOT NULL,
        kategori_aroma TEXT NOT NULL,
        konsentrasi TEXT NOT NULL,
        gender TEXT NOT NULL,
        ukuran_ml INTEGER NOT NULL,
        harga_contoh_rupiah INTEGER NOT NULL,
        stok INTEGER NOT NULL,
        rating_contoh REAL NOT NULL,
        top_notes TEXT NOT NULL,
        middle_notes TEXT NOT NULL,
        base_notes TEXT NOT NULL,
        deskripsi TEXT NOT NULL,
        foto TEXT NOT NULL,
        dibuat_pada TEXT NOT NULL,
        diubah_pada TEXT NOT NULL
      )
    ''');
  }

  Map<String, Object?> _barisParfum(Parfum parfum) {
    return <String, Object?>{
      'nama': parfum.nama,
      'brand': parfum.brand,
      'kategori_aroma': parfum.kategoriAroma,
      'konsentrasi': parfum.konsentrasi,
      'gender': parfum.gender,
      'ukuran_ml': parfum.ukuranMl,
      'harga_contoh_rupiah': parfum.hargaContohRupiah,
      'stok': parfum.stok,
      'rating_contoh': parfum.ratingContoh,
      'top_notes': parfum.topNotes,
      'middle_notes': parfum.middleNotes,
      'base_notes': parfum.baseNotes,
      'deskripsi': parfum.deskripsi,
      'foto': parfum.foto,
    };
  }

  @override
  Future<List<Parfum>> muatParfumLokal() async {
    final db = await _db;
    final rows = await db.query(
      tabelParfumLokal,
      orderBy: 'dibuat_pada DESC, id DESC',
    );
    return rows
        .map(
          (row) => Parfum.fromJson(<String, dynamic>{
            ...row,
            'id': Parfum.idLokalOffset + (row['id'] as int),
          }),
        )
        .toList(growable: false);
  }

  @override
  Future<Parfum> tambahParfumLokal(Parfum parfum) async {
    final db = await _db;
    final sekarang = DateTime.now().toIso8601String();
    final rowId = await db.insert(tabelParfumLokal, <String, Object?>{
      ..._barisParfum(parfum),
      'dibuat_pada': sekarang,
      'diubah_pada': sekarang,
    });
    return parfum.copyWith(id: Parfum.idLokalOffset + rowId);
  }

  @override
  Future<void> ubahParfumLokal(Parfum parfum) async {
    final db = await _db;
    await db.update(
      tabelParfumLokal,
      <String, Object?>{
        ..._barisParfum(parfum),
        'diubah_pada': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [parfum.id - Parfum.idLokalOffset],
    );
  }

  @override
  Future<void> hapusParfumLokal(int parfumId) async {
    final db = await _db;
    await db.delete(
      tabelParfumLokal,
      where: 'id = ?',
      whereArgs: [parfumId - Parfum.idLokalOffset],
    );
  }

  Parfum _parfumDariBaris(Map<String, Object?> row) {
    return Parfum.fromJson(<String, dynamic>{
      ...row,
      'id': row['parfum_id'],
    });
  }
}
