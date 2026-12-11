import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Logo Sillage: ikon droplet dalam kotak membulat gradasi amber-cokelat.
/// Dibuat murni dengan widget, tanpa file gambar eksternal.
class SillageLogo extends StatelessWidget {
  const SillageLogo({super.key, this.size = 84});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.amberLight, AppTheme.amber, AppTheme.brown],
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: AppTheme.brown.withOpacity(0.25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Icon(
        Icons.water_drop_rounded,
        color: Colors.white,
        size: size * 0.52,
      ),
    );
  }
}
