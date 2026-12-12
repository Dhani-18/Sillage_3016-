import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Foto parfum dari jaringan dengan header mirip browser dan cadangan
/// proksi gambar ukuran kecil, supaya foto tetap tampil di perangkat
/// yang menolak permintaan gambar polos. Bila keduanya gagal, tampil
/// placeholder botol parfum di atas latar krem.
class ParfumImage extends StatelessWidget {
  const ParfumImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;

  static const Map<String, String> _headers = {
    'User-Agent':
        'Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 '
            '(KHTML, like Gecko) Chrome/120.0 Mobile Safari/537.36',
    'Accept': 'image/avif,image/webp,image/png,image/jpeg,*/*',
  };

  String get _proxyUrl =>
      'https://images.weserv.nl/?url=${Uri.encodeComponent(url)}&w=400';

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      color: AppTheme.creamDark,
      alignment: Alignment.center,
      child: const Icon(
        Icons.spa_outlined,
        color: AppTheme.navySoft,
        size: 28,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return _placeholder();
    return Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      headers: _headers,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          width: width,
          height: height,
          color: AppTheme.creamDark,
          alignment: Alignment.center,
          child: const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Image.network(
          _proxyUrl,
          width: width,
          height: height,
          fit: fit,
          headers: _headers,
          errorBuilder: (context, error, stackTrace) => _placeholder(),
        );
      },
    );
  }
}
