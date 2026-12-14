import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sillage_3016/main.dart';
import 'package:sillage_3016/models/parfum.dart';
import 'package:sillage_3016/providers/katalog_provider.dart';
import 'package:sillage_3016/services/auth_service.dart';
import 'package:sillage_3016/services/parfum_service.dart';

import 'helpers/fake_auth_service.dart';

class _FakeService extends ParfumService {
  @override
  Future<List<Parfum>> fetchKatalog() async => const <Parfum>[];
}

void main() {
  group('pesan error Firebase Auth berbahasa Indonesia', () {
    test('kode umum diterjemahkan', () {
      expect(pesanErrorAuth('invalid-email'), contains('tidak valid'));
      expect(pesanErrorAuth('invalid-credential'), contains('salah'));
      expect(pesanErrorAuth('email-already-in-use'), contains('terdaftar'));
      expect(pesanErrorAuth('weak-password'), contains('lemah'));
      expect(
        pesanErrorAuth('network-request-failed'),
        contains('koneksi internet'),
      );
      expect(pesanErrorAuth('kode-asing'), contains('Terjadi kesalahan'));
    });
  });

  testWidgets('belum masuk: gerbang menampilkan halaman masuk', (tester) async {
    await tester.pumpWidget(SillageApp(authService: FakeAuthService()));
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke Sillage'), findsOneWidget);
    expect(find.text('Katalog Parfum'), findsNothing);
  });

  testWidgets('sudah masuk: gerbang langsung membuka katalog', (tester) async {
    await tester.pumpWidget(
      SillageApp(
        katalogProvider: KatalogProvider(service: _FakeService()),
        authService: FakeAuthService(
          penggunaAwal: FakeAuthService.penggunaContoh,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Katalog Parfum'), findsOneWidget);
    expect(find.text('Masuk ke Sillage'), findsNothing);
  });

  testWidgets('password salah menampilkan pesan Bahasa Indonesia',
      (tester) async {
    await tester.pumpWidget(SillageApp(authService: FakeAuthService()));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'dhani@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'PasswordSalah1',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Email atau password salah'), findsOneWidget);
    expect(find.text('Katalog Parfum'), findsNothing);
  });

  testWidgets('daftar akun baru langsung membuka katalog', (tester) async {
    await tester.pumpWidget(
      SillageApp(
        katalogProvider: KatalogProvider(service: _FakeService()),
        authService: FakeAuthService(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama'),
      'Pengguna Baru',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'baru@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'Rahasia123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Katalog Parfum'), findsOneWidget);
  });

  testWidgets('lupa password mengirim email reset', (tester) async {
    final auth = FakeAuthService();
    await tester.pumpWidget(SillageApp(authService: auth));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'dhani@example.com',
    );
    await tester.tap(find.text('Lupa password?'));
    await tester.pumpAndSettle();

    expect(auth.emailResetTerkirim, ['dhani@example.com']);
    expect(find.textContaining('Email reset password dikirim'), findsOneWidget);
  });
}
