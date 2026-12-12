import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'pages/login_page.dart';
import 'providers/katalog_provider.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const SillageApp());
}

/// Sillage 3016 — aplikasi katalog parfum.
class SillageApp extends StatelessWidget {
  const SillageApp({super.key, this.katalogProvider});

  /// Bisa diisi provider dengan service palsu untuk pengujian.
  final KatalogProvider? katalogProvider;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<KatalogProvider>(
      create: (_) => katalogProvider ?? KatalogProvider(),
      child: MaterialApp(
        title: 'Sillage 3016',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const LoginPage(),
      ),
    );
  }
}
