import 'dart:async';

import 'package:sillage_3016/services/auth_service.dart';

/// Layanan autentikasi palsu untuk pengujian: meniru perilaku
/// Firebase Auth (aliran `authStateChanges`, sesi tersimpan, dan
/// kesalahan berkode) tanpa menyentuh jaringan atau Firebase asli.
///
/// Akun contoh yang sudah terdaftar: `dhani@example.com` dengan
/// password `Rahasia123`. Pendaftaran email baru langsung membuat
/// sesi masuk, sama seperti Firebase.
class FakeAuthService implements AuthService {
  FakeAuthService({SillageUser? penggunaAwal}) : _currentUser = penggunaAwal {
    if (penggunaAwal != null) {
      _akun[penggunaAwal.email] = _Akun(penggunaAwal.nama, 'Rahasia123');
    }
  }

  static const SillageUser penggunaContoh = SillageUser(
    uid: 'uid-dhani',
    email: 'dhani@example.com',
    nama: 'Dhani Uji',
  );

  final Map<String, _Akun> _akun = <String, _Akun>{
    penggunaContoh.email: const _Akun('Dhani Uji', 'Rahasia123'),
  };
  final StreamController<SillageUser?> _controller =
      StreamController<SillageUser?>.broadcast();

  SillageUser? _currentUser;

  /// Email yang pernah diminta reset password, untuk diperiksa test.
  final List<String> emailResetTerkirim = <String>[];

  /// Berapa kali keluar dipanggil, untuk diperiksa test.
  int jumlahKeluar = 0;

  @override
  Stream<SillageUser?> authStateChanges() async* {
    yield _currentUser;
    yield* _controller.stream;
  }

  @override
  SillageUser? get currentUser => _currentUser;

  void _setUser(SillageUser? user) {
    _currentUser = user;
    _controller.add(user);
  }

  @override
  Future<SillageUser> masuk({
    required String email,
    required String password,
  }) async {
    final akun = _akun[email.trim()];
    if (akun == null || akun.password != password) {
      throw AuthException(pesanErrorAuth('invalid-credential'));
    }
    final user = SillageUser(
      uid: 'uid-${email.trim()}',
      email: email.trim(),
      nama: akun.nama,
    );
    _setUser(user);
    return user;
  }

  @override
  Future<SillageUser> daftar({
    required String nama,
    required String email,
    required String password,
  }) async {
    if (_akun.containsKey(email.trim())) {
      throw AuthException(pesanErrorAuth('email-already-in-use'));
    }
    _akun[email.trim()] = _Akun(nama.trim(), password);
    final user = SillageUser(
      uid: 'uid-${email.trim()}',
      email: email.trim(),
      nama: nama.trim(),
    );
    _setUser(user);
    return user;
  }

  @override
  Future<void> keluar() async {
    jumlahKeluar++;
    _setUser(null);
  }

  @override
  Future<void> kirimEmailResetPassword(String email) async {
    if (!_akun.containsKey(email.trim())) {
      throw AuthException(pesanErrorAuth('user-not-found'));
    }
    emailResetTerkirim.add(email.trim());
  }
}

class _Akun {
  const _Akun(this.nama, this.password);

  final String? nama;
  final String password;
}
