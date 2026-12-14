import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/katalog_provider.dart';
import '../providers/pengaturan_provider.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_gate.dart';
import '../widgets/identity_footer.dart';
import '../widgets/sillage_logo.dart';

/// Halaman pengaturan dan profil Sillage.
///
/// Isinya mengikuti pola halaman pengaturan ResepKu: kepala profil,
/// pilihan tampilan (mode gelap navy dan tampilan grid katalog, keduanya
/// disimpan dengan shared_preferences), pengelolaan favorit (hapus
/// semua favorit dari SQLite), informasi akun Firebase yang sedang
/// masuk, dan tombol keluar yang mengakhiri sesi Firebase Auth.
class PengaturanPage extends StatelessWidget {
  const PengaturanPage({super.key});

  Future<void> _konfirmasiHapusSemuaFavorit(BuildContext context) async {
    final katalog = context.read<KatalogProvider>();
    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus semua favorit?'),
        content: Text(
          '${katalog.jumlahFavorit} parfum favorit akan dihapus dari '
          'penyimpanan lokal. Tindakan ini tidak bisa diurungkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus Semua'),
          ),
        ],
      ),
    );
    if (setuju != true || !context.mounted) return;
    await katalog.hapusSemuaFavorit();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Semua favorit telah dihapus')),
    );
  }

  void _infoAkun(BuildContext context) {
    final user = context.read<AuthService>().currentUser;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Akun Sillage'),
        content: Text(
          user == null
              ? 'Belum ada akun yang masuk.'
              : 'Masuk sebagai ${user.namaTampil}\n${user.email}\n\n'
                  'Akun terhubung dengan Firebase Authentication '
                  '(email dan password).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _konfirmasiKeluar(BuildContext context) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari Sillage?'),
        content: const Text(
          'Kamu akan kembali ke halaman masuk. Favorit dan '
          'pengaturanmu tetap tersimpan di perangkat ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (setuju != true || !context.mounted) return;
    try {
      await context.read<AuthService>().keluar();
    } on AuthException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.pesan)),
      );
      return;
    }
    if (!context.mounted) return;
    // Sesi berakhir: authStateChanges mengeluarkan null dan AuthGate
    // menampilkan halaman masuk lagi.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const AuthGate()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pengaturan = context.watch<PengaturanProvider>();
    final katalog = context.watch<KatalogProvider>();
    final user = context.read<AuthService>().currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        const SillageLogo(size: 56),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?.namaTampil ?? 'Pengguna Sillage',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: context.teksUtama,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                user?.email ?? 'Katalog parfum Sillage 3016',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: context.teksSekunder,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${katalog.jumlahFavorit} parfum favorit',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: context.teksAksen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _judulBagian(context, 'Tampilan'),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        secondary: const Icon(Icons.dark_mode_outlined),
                        title: const Text('Mode Gelap'),
                        subtitle: const Text(
                          'Tema navy pekat dengan aksen emas',
                        ),
                        value: pengaturan.modeGelap,
                        onChanged: pengaturan.setModeGelap,
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        secondary: const Icon(Icons.grid_view_rounded),
                        title: const Text('Tampilan Grid'),
                        subtitle: const Text(
                          'Katalog tampil sebagai grid dua kolom',
                        ),
                        value: katalog.gridView,
                        onChanged: katalog.setGridView,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _judulBagian(context, 'Data Lokal'),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.favorite_border_rounded),
                    title: const Text('Hapus Semua Favorit'),
                    subtitle: Text(
                      katalog.jumlahFavorit == 0
                          ? 'Belum ada parfum favorit'
                          : '${katalog.jumlahFavorit} parfum favorit '
                              'tersimpan di SQLite',
                    ),
                    enabled: katalog.jumlahFavorit > 0,
                    onTap: () => _konfirmasiHapusSemuaFavorit(context),
                  ),
                ),
                const SizedBox(height: 20),
                _judulBagian(context, 'Akun'),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.person_outline_rounded),
                        title: const Text('Informasi Akun'),
                        subtitle:
                            Text(user?.email ?? 'Akun pengguna Sillage 3016'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _infoAkun(context),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.logout_rounded,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        title: Text(
                          'Keluar',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                        subtitle: const Text('Kembali ke halaman masuk'),
                        onTap: () => _konfirmasiKeluar(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const IdentityFooter(),
        ],
      ),
    );
  }

  Widget _judulBagian(BuildContext context, String judul) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        judul,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: context.teksAksen,
        ),
      ),
    );
  }
}
