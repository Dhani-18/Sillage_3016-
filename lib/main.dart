import 'package:flutter/material.dart';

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
      home: Scaffold(
        appBar: AppBar(title: const Text('Sillage 3016')),
        body: const Center(child: Text('Katalog parfum Sillage')),
      ),
    );
  }
}
