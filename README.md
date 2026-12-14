# Sillage 3016

Aplikasi katalog parfum berbasis Flutter untuk Proyek Akhir Praktikum
Aplikasi Mobile (mengikuti panduan `Tugas_Proyek_Akhir_AppMob.pdf`,
fitur wajib W1–W10).

- **Nama aplikasi:** Sillage 3016
- **Pemilik:** Abdullah Al Ramadhani
- **NIM:** 2411533016
- **Application ID:** `dev.appmob.dhani.sillage_3016`
- **Repo aplikasi:** https://github.com/Dhani-18/Sillage_3016-
- **API katalog (buatan sendiri):**
  https://raw.githubusercontent.com/Dhani-18/parfum-api/main/api/parfum.json
  (repo: https://github.com/Dhani-18/parfum-api)

## Tentang aplikasi

Sillage adalah katalog parfum digital untuk orang yang ingin mengenal
parfum sebelum membeli: jelajahi 25 parfum dari 23 brand (termasuk
brand lokal Indonesia) berdasarkan kategori aroma dan gender, lihat
piramida notes-nya (top, middle, dan base notes), konsentrasi, ukuran,
harga contoh, stok, dan rating contoh, lalu simpan yang disukai
sebagai favorit. Pengguna juga bisa menambahkan parfum lokal sendiri
(tambah, ubah, hapus) yang tersimpan di perangkat.

Struktur aplikasi mengikuti pola referensi ResepKu: halaman
masuk/daftar, katalog tampilan list dan grid, halaman detail,
favorit, tambah data lokal, dan halaman pengaturan, dengan footer
identitas NIM dan nama di semua halaman. Tema visualnya sendiri:
navy `#14264C`, putih krem `#FAF5EC`, dan emas sampanye `#C6A15B`,
dengan logo jejak aroma (sillage) membentuk huruf S mengelilingi
siluet botol parfum.

Data katalog dibaca dari API JSON statis buatan sendiri yang di-host
di GitHub (25 parfum, 8 kategori aroma). Autentikasi memakai Firebase
Authentication (email dan password, proyek Firebase `sillage-3016`).
Favorit dan parfum lokal disimpan di SQLite; pengaturan tampilan
(mode gelap dan tampilan grid) disimpan di shared_preferences.

## Pemenuhan fitur wajib W1–W10

| Kode | Fitur | Pemenuhan di Sillage | File utama |
|---|---|---|---|
| W1 | Navigasi dan passing data | Halaman masuk, daftar, katalog, detail, favorit, form parfum lokal, dan pengaturan; data parfum dikirim ke halaman detail lewat constructor | `lib/pages/` |
| W2 | List/grid dan gambar | Katalog `ListView.separated` dan `GridView.builder` yang bisa diganti; foto network dengan `loadingBuilder` dan `errorBuilder`; aset logo lokal dan font kustom Poppins | `lib/pages/katalog_page.dart`, `lib/widgets/parfum_image.dart`, `assets/` |
| W3 | State bersama (Provider) | `KatalogProvider` (katalog, filter, favorit) dan `PengaturanProvider` dipakai di katalog, detail, favorit, dan pengaturan; `context.watch` untuk tampilan, `context.read` untuk aksi | `lib/providers/` |
| W4 | Integrasi REST API | Model `Parfum.fromJson`; HTTP di service terpisah dengan pemeriksaan `statusCode` dan timeout 20 detik; keadaan loading, data, kosong, dan error dengan tombol Coba Lagi | `lib/models/parfum.dart`, `lib/services/parfum_service.dart` |
| W5 | Penyimpanan lokal | Mode gelap dan tampilan grid di shared_preferences; favorit dan parfum lokal (tambah, tampil, ubah, hapus) di sqflite, tetap ada setelah aplikasi ditutup | `lib/services/local_database.dart`, `lib/providers/pengaturan_provider.dart` |
| W6 | Animasi dan gesture | `Hero` foto katalog/favorit ke detail, `AnimatedSwitcher` pilihan ukuran ml, swipe-to-delete favorit dengan tombol Urungkan, tekan lama untuk menu, dan pull-to-refresh katalog | `lib/pages/detail_parfum_page.dart`, `lib/pages/favorit_page.dart`, `lib/pages/katalog_page.dart` |
| W7 | Autentikasi Firebase | Registrasi, login, logout, dan lupa password email/password dengan Firebase Auth; pesan error Bahasa Indonesia; halaman utama hanya setelah login lewat `authStateChanges` | `lib/services/auth_service.dart`, `lib/widgets/auth_gate.dart`, `lib/firebase_options.dart` |
| W8 | Pengujian | 47 test lulus (unit dan widget) memakai fake service, bukan jaringan atau Firebase asli; `flutter analyze` tanpa masalah | `test/`, `test/helpers/fake_auth_service.dart` |
| W9 | APK rilis | Ikon launcher dari logo Sillage (termasuk adaptive icon), label "Sillage 3016", izin `INTERNET` di AndroidManifest utama, signing rilis kondisional dari `android/key.properties` (keystore tidak masuk Git) | `android/app/src/main/AndroidManifest.xml`, `android/app/build.gradle` |
| W10 | Identitas proyek | Nama proyek `sillage_3016`, applicationId `dev.appmob.dhani.sillage_3016`, label di HP "Sillage 3016", footer identitas NIM dan nama | `pubspec.yaml`, `android/app/build.gradle`, `lib/widgets/identity_footer.dart` |

Fitur bonus yang ikut terpenuhi: pencarian dan filter kategori dengan
debounce 350 ms.

## Cara menjalankan

Pastikan Flutter SDK (stable, Dart 3) sudah terpasang, lalu:

```bash
git clone https://github.com/Dhani-18/Sillage_3016-.git
cd Sillage_3016-
flutter pub get
flutter run
```

Konfigurasi Firebase Android (`android/app/google-services.json` dan
`lib/firebase_options.dart`) sudah termasuk di repo, jadi aplikasi
langsung terhubung ke proyek Firebase `sillage-3016`. Untuk masuk,
daftar dulu dengan email dan password (minimal 8 karakter, ada huruf
besar, huruf kecil, dan angka), atau masuk dengan akun yang sudah
terdaftar.

Memeriksa kode dan menjalankan test (test memakai fake, tidak
menyentuh jaringan):

```bash
flutter analyze
flutter test
```

## Membangun APK rilis bertanda tangan

APK pengumpulan harus ditandatangani keystore sendiri. Keystore dan
password tidak pernah masuk Git (sudah diabaikan `.gitignore`).

1. Buat keystore sekali saja (simpan berkas dan password-nya baik-baik):

   ```bash
   keytool -genkey -v -keystore android/upload-keystore.jks \
     -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. Salin `android/key.properties.example` menjadi
   `android/key.properties`, lalu isi password dan alias sesuai
   keystore yang dibuat. `storeFile=../upload-keystore.jks` berarti
   keystore berada di folder `android/`.
3. Bangun APK rilis:

   ```bash
   flutter build apk --release
   ```

   Hasilnya di `build/app/outputs/flutter-apk/app-release.apk`.
   Tanpa `android/key.properties`, build release memakai kunci debug
   (hanya untuk mencoba, bukan untuk pengumpulan).
4. Pasang APK di HP tanpa `flutter run` untuk membuktikan W9, lalu
   salin dan ganti namanya menjadi
   `AppMob-UAS-2411533016-AbdullahAlRamadhani.apk` untuk pengumpulan.

## Struktur singkat

```text
lib/
  main.dart                 inisialisasi Firebase + gerbang auth
  firebase_options.dart     konfigurasi Firebase (hasil flutterfire)
  models/parfum.dart        model + fromJson
  services/                 API katalog, SQLite lokal, autentikasi
  providers/                state katalog/favorit dan pengaturan
  pages/                    masuk, daftar, katalog, detail, favorit,
                            form parfum lokal, pengaturan
  widgets/                  logo, footer identitas, gambar parfum,
                            gerbang authStateChanges
  theme/app_theme.dart      tema navy, krem, emas (terang dan gelap)
test/                       unit dan widget test dengan fake service
```
