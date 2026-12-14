import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sillage_3016/main.dart';

import 'helpers/fake_auth_service.dart';

void main() {
  testWidgets('halaman login tampil lengkap dengan footer identitas',
      (tester) async {
    await tester.pumpWidget(SillageApp(authService: FakeAuthService()));
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke Sillage'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Email'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Password'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Masuk'), findsOneWidget);
    expect(find.text('Lupa password?'), findsOneWidget);
    expect(
      find.text('2411533016 • Abdullah Al Ramadhani'),
      findsOneWidget,
    );
  });

  testWidgets('validasi login menolak email dan password kosong',
      (tester) async {
    await tester.pumpWidget(SillageApp(authService: FakeAuthService()));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pump();

    expect(find.text('Email tidak boleh kosong'), findsOneWidget);
    expect(find.text('Password tidak boleh kosong'), findsOneWidget);
  });

  testWidgets('navigasi ke halaman register bekerja', (tester) async {
    await tester.pumpWidget(SillageApp(authService: FakeAuthService()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Buat akun Sillage'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Nama'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Daftar'), findsOneWidget);
    expect(
      find.text('2411533016 • Abdullah Al Ramadhani'),
      findsOneWidget,
    );
  });
}
