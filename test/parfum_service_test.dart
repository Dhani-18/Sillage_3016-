import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sillage_3016/services/parfum_service.dart';

void main() {
  group('ParfumService.fetchKatalog', () {
    test('mengembalikan daftar parfum dari respons 200', () async {
      final service = ParfumService(
        client: MockClient((request) async {
          expect(request.url.toString(), ParfumService.katalogUrl);
          return http.Response(
            jsonEncode([
              {
                'id': 1,
                'nama': 'Tobacco Vanille',
                'brand': 'Tom Ford',
                'konsentrasi': 'EDP',
                'rating_contoh': 4.8,
              },
              {
                'id': 3,
                'nama': 'Sauvage',
                'brand': 'Dior',
                'konsentrasi': 'EDT',
                'rating_contoh': 4.7,
              },
            ]),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );

      final katalog = await service.fetchKatalog();

      expect(katalog, hasLength(2));
      expect(katalog.first.nama, 'Tobacco Vanille');
      expect(katalog.last.brand, 'Dior');
    });

    test('respons bukan 200 menjadi ParfumServiceException', () async {
      final service = ParfumService(
        client: MockClient((_) async => http.Response('Not Found', 404)),
      );

      expect(
        service.fetchKatalog(),
        throwsA(
          isA<ParfumServiceException>()
              .having((e) => e.message, 'message', contains('404')),
        ),
      );
    });

    test('isi bukan daftar JSON menjadi ParfumServiceException', () async {
      final service = ParfumService(
        client: MockClient(
          (_) async => http.Response('{"bukan": "daftar"}', 200),
        ),
      );

      expect(
        service.fetchKatalog(),
        throwsA(isA<ParfumServiceException>()),
      );
    });

    test('koneksi gagal menjadi pesan yang ramah pengguna', () async {
      final service = ParfumService(
        client: MockClient(
          (_) async => throw http.ClientException('gagal'),
        ),
      );

      expect(
        service.fetchKatalog(),
        throwsA(
          isA<ParfumServiceException>().having(
            (e) => e.message,
            'message',
            contains('Periksa koneksi internet'),
          ),
        ),
      );
    });
  });
}
