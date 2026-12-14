import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'pages/login_page.dart';
import 'providers/katalog_provider.dart';
import 'providers/pengaturan_provider.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const SillageApp());
}

/// Sillage 3016 — aplikasi katalog parfum.
class SillageApp extends StatelessWidget {
  const SillageApp({super.key, this.katalogProvider, this.pengaturanProvider});

  /// Bisa diisi provider dengan service palsu untuk pengujian.
  final KatalogProvider? katalogProvider;

  /// Bisa diisi provider pengaturan untuk pengujian mode gelap.
  final PengaturanProvider? pengaturanProvider;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<KatalogProvider>(
          create: (_) => katalogProvider ?? KatalogProvider(),
        ),
        ChangeNotifierProvider<PengaturanProvider>(
          create: (_) => pengaturanProvider ?? PengaturanProvider(),
        ),
      ],
      child: Consumer<PengaturanProvider>(
        builder: (context, pengaturan, _) => MaterialApp(
          title: 'Sillage 3016',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: pengaturan.themeMode,
          home: const LoginPage(),
        ),
      ),
    );
  }
}
