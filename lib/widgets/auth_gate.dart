import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../pages/katalog_page.dart';
import '../pages/login_page.dart';
import '../services/auth_service.dart';
import 'identity_footer.dart';
import 'sillage_logo.dart';

/// Gerbang autentikasi Sillage (W7).
///
/// Mendengarkan `authStateChanges`: selama status masuk belum
/// diketahui tampil layar muat, pengguna yang sudah masuk diarahkan
/// ke katalog, dan yang belum masuk diarahkan ke halaman masuk.
/// Dengan begitu halaman utama tidak bisa dibuka sebelum login, dan
/// sesi yang masih tersimpan langsung membuka katalog saat aplikasi
/// dibuka kembali.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthService>();
    return StreamBuilder<SillageUser?>(
      stream: auth.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Column(
              children: [
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SillageLogo(),
                        SizedBox(height: 24),
                        CircularProgressIndicator(),
                      ],
                    ),
                  ),
                ),
                IdentityFooter(),
              ],
            ),
          );
        }
        if (snapshot.hasError) {
          return const Scaffold(
            body: Column(
              children: [
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 28),
                      child: Text(
                        'Gagal memeriksa status masuk. '
                        'Periksa koneksi internet lalu buka kembali aplikasi.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
                IdentityFooter(),
              ],
            ),
          );
        }
        if (snapshot.data != null) {
          return const KatalogPage();
        }
        return const LoginPage();
      },
    );
  }
}
