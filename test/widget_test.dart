import 'package:flutter_test/flutter_test.dart';
import 'package:sillage_3016/main.dart';

void main() {
  testWidgets('halaman awal menampilkan logo dan footer identitas',
      (tester) async {
    await tester.pumpWidget(const SillageApp());
    expect(find.text('Sillage'), findsOneWidget);
    expect(find.text('2411533016 • Abdullah Al Ramadhani'), findsOneWidget);
  });
}
