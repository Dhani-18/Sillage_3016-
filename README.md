# Sillage 3016

Aplikasi katalog parfum berbasis Flutter untuk proyek akhir Praktikum
Aplikasi Mobile.

- **Nama aplikasi:** Sillage
- **Pemilik:** Abdullah Al Ramadhani
- **NIM:** 2411533016
- **Application ID:** `dev.appmob.dhani.sillage_3016`

## Tentang aplikasi

Sillage adalah katalog parfum digital. Pengguna dapat menjelajahi
parfum berdasarkan brand dan kategori aroma, melihat detail parfum
beserta piramida notes-nya (top, middle, dan base notes), lalu
menyimpan parfum yang disukai sebagai favorit.

Struktur aplikasi mengikuti pola referensi ResepKu: halaman
masuk/daftar, katalog dengan tampilan list dan grid, halaman detail,
favorit, tambah data lokal, dan halaman pengaturan, dengan footer
identitas NIM dan nama di semua halaman.

Data katalog dibaca dari API parfum buatan sendiri (JSON statis yang
di-host di GitHub), berisi 25 parfum dari 23 brand termasuk brand
lokal Indonesia.

## Rencana fitur

- [x] Tema aplikasi, logo, dan font Poppins
- [x] Halaman login dan register dengan validasi form
- [ ] Model parfum dan service pembaca API
- [ ] Katalog parfum tampilan list dengan Provider
- [ ] Tampilan grid, pencarian, dan filter kategori aroma
- [ ] Halaman detail parfum dengan animasi Hero
- [ ] Favorit yang tersimpan di SQLite
- [ ] Pengaturan (mode gelap, tampilan grid) di SharedPreferences
- [ ] Tambah, edit, dan hapus parfum lokal
- [ ] Autentikasi Firebase (email dan password)

## Cara menjalankan

Pastikan Flutter SDK sudah terpasang, lalu:

```bash
flutter pub get
flutter run
```

Untuk memeriksa kode dan menjalankan test:

```bash
flutter analyze
flutter test
```
