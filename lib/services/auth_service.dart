import 'package:firebase_auth/firebase_auth.dart';

/// Pengguna Sillage yang sudah masuk, lepas dari tipe Firebase supaya
/// halaman dan pengujian tidak bergantung langsung pada Firebase.
class SillageUser {
  const SillageUser({required this.uid, required this.email, this.nama});

  final String uid;
  final String email;
  final String? nama;

  /// Nama yang ditampilkan di halaman pengaturan.
  String get namaTampil =>
      (nama != null && nama!.trim().isNotEmpty) ? nama!.trim() : email;
}

/// Kesalahan autentikasi dengan pesan Bahasa Indonesia yang siap
/// ditampilkan ke pengguna.
class AuthException implements Exception {
  const AuthException(this.pesan);

  final String pesan;

  @override
  String toString() => pesan;
}

/// Kontrak autentikasi Sillage (W7): registrasi, masuk, keluar, dan
/// lupa password dengan email dan password.
///
/// Implementasi aslinya [FirebaseAuthService]; pengujian memakai
/// layanan palsu yang mengimplementasikan kontrak yang sama.
abstract class AuthService {
  /// Aliran status masuk: pengguna bila sudah masuk, `null` bila belum.
  /// Gerbang aplikasi (`AuthGate`) mendengarkan aliran ini lewat
  /// `authStateChanges` Firebase, jadi halaman utama hanya terbuka
  /// setelah pengguna benar-benar masuk.
  Stream<SillageUser?> authStateChanges();

  /// Pengguna yang sedang masuk, atau `null`.
  SillageUser? get currentUser;

  Future<SillageUser> masuk({required String email, required String password});

  Future<SillageUser> daftar({
    required String nama,
    required String email,
    required String password,
  });

  Future<void> keluar();

  Future<void> kirimEmailResetPassword(String email);
}

/// Menerjemahkan kode kesalahan Firebase Auth menjadi pesan Bahasa
/// Indonesia. Dipisah sebagai fungsi murni supaya mudah diuji.
String pesanErrorAuth(String kode) {
  switch (kode) {
    case 'invalid-email':
      return 'Format email tidak valid.';
    case 'user-disabled':
      return 'Akun ini telah dinonaktifkan.';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
      return 'Email atau password salah. Periksa kembali, ya.';
    case 'email-already-in-use':
      return 'Email ini sudah terdaftar. Silakan masuk.';
    case 'weak-password':
      return 'Password terlalu lemah. Gunakan minimal 8 karakter '
          'dengan huruf besar, huruf kecil, dan angka.';
    case 'operation-not-allowed':
      return 'Masuk dengan email dan password belum diaktifkan.';
    case 'network-request-failed':
      return 'Tidak ada koneksi internet. Periksa jaringanmu lalu coba lagi.';
    case 'too-many-requests':
      return 'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.';
    case 'requires-recent-login':
      return 'Demi keamanan, silakan masuk ulang terlebih dahulu.';
    default:
      return 'Terjadi kesalahan. Coba lagi sebentar lagi.';
  }
}

/// Autentikasi asli memakai Firebase Authentication (email/password)
/// pada proyek Firebase `sillage-3016`.
class FirebaseAuthService implements AuthService {
  FirebaseAuthService([FirebaseAuth? auth]) : _authOverride = auth;

  final FirebaseAuth? _authOverride;

  // Diakses malas (lazy) supaya membuat layanan ini tidak menyentuh
  // Firebase sebelum `Firebase.initializeApp` selesai di `main`.
  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;

  SillageUser? _dariFirebase(User? user) {
    if (user == null) return null;
    return SillageUser(
      uid: user.uid,
      email: user.email ?? '',
      nama: user.displayName,
    );
  }

  @override
  Stream<SillageUser?> authStateChanges() =>
      _auth.authStateChanges().map(_dariFirebase);

  @override
  SillageUser? get currentUser => _dariFirebase(_auth.currentUser);

  @override
  Future<SillageUser> masuk({
    required String email,
    required String password,
  }) async {
    try {
      final hasil = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return _dariFirebase(hasil.user)!;
    } on FirebaseAuthException catch (e) {
      throw AuthException(pesanErrorAuth(e.code));
    }
  }

  @override
  Future<SillageUser> daftar({
    required String nama,
    required String email,
    required String password,
  }) async {
    try {
      final hasil = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = hasil.user!;
      await user.updateDisplayName(nama.trim());
      await user.reload();
      return _dariFirebase(_auth.currentUser) ??
          SillageUser(uid: user.uid, email: email.trim(), nama: nama.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(pesanErrorAuth(e.code));
    }
  }

  @override
  Future<void> keluar() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      throw AuthException(pesanErrorAuth(e.code));
    }
  }

  @override
  Future<void> kirimEmailResetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(pesanErrorAuth(e.code));
    }
  }
}
