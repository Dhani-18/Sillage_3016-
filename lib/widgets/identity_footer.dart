import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Footer identitas navy di semua halaman, mengikuti pola ResepKu.
class IdentityFooter extends StatelessWidget {
  const IdentityFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppTheme.navyDark,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      child: const Text(
        '2411533016 • Abdullah Al Ramadhani',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Poppins',
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
