import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Logo Sillage: jejak aroma (sillage) berupa pita navy yang membentuk
/// huruf S dan melingkungi siluet botol parfum emas sampanye di atas
/// latar krem. Sederhana, elegan, dan tidak pasaran — bukan ikon droplet
/// generik. File sumber: assets/images/sillage_logo.webp.
class SillageLogo extends StatelessWidget {
  const SillageLogo({super.key, this.size = 84});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: AppTheme.creamDark),
        boxShadow: [
          BoxShadow(
            color: AppTheme.navy.withOpacity(0.18),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.28),
        child: Image.asset(
          'assets/images/sillage_logo.webp',
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
