import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import 'widgets/identity_footer.dart';
import 'widgets/sillage_logo.dart';

void main() {
  runApp(const SillageApp());
}

/// Sillage 3016 — aplikasi katalog parfum.
class SillageApp extends StatelessWidget {
  const SillageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sillage 3016',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SillageLogo(size: 96),
              SizedBox(height: 16),
              Text(
                'Sillage',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 4),
              Text('Katalog parfum'),
            ],
          ),
        ),
        bottomNavigationBar: IdentityFooter(),
      ),
    );
  }
}
