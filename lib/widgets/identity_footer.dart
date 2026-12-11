import 'package:flutter/material.dart';

/// Footer identitas hitam di semua halaman, seperti referensi ResepKu.
class IdentityFooter extends StatelessWidget {
  const IdentityFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.black,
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
