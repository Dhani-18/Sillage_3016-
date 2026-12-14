import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/katalog_provider.dart';
import 'providers/pengaturan_provider.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';
import 'widgets/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(SillageApp(authService: FirebaseAuthService()));
}

/// Sillage 3016 — aplikasi katalog parfum.
class SillageApp extends StatelessWidget {
  const SillageApp({
    super.key,
    this.katalogProvider,
    this.pengaturanProvider,
    this.authService,
  });

  /// Bisa diisi provider dengan service palsu untuk pengujian.
  final KatalogProvider? katalogProvider;

  /// Bisa diisi provider pengaturan untuk pengujian mode gelap.
  final PengaturanProvider? pengaturanProvider;

  /// Layanan autentikasi; pengujian mengisinya dengan layanan palsu,
  /// aplikasi asli memakai Firebase Auth dari `main`.
  final AuthService? authService;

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
        Provider<AuthService>.value(
          value: authService ?? FirebaseAuthService(),
        ),
      ],
      child: Consumer<PengaturanProvider>(
        builder: (context, pengaturan, _) => MaterialApp(
          title: 'Sillage 3016',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: pengaturan.themeMode,
          home: const AuthGate(),
        ),
      ),
    );
  }
}
