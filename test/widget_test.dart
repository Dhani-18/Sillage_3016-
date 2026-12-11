import 'package:flutter_test/flutter_test.dart';
import 'package:sillage_3016/main.dart';

void main() {
  testWidgets('halaman awal menampilkan nama aplikasi', (tester) async {
    await tester.pumpWidget(const SillageApp());
    expect(find.text('Katalog parfum Sillage'), findsOneWidget);
  });
}
