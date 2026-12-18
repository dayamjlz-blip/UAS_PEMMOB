import 'package:dapur_kos/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('DapurKos menampilkan kerangka navigasi utama', (tester) async {
    await tester.pumpWidget(const DapurKosApp());
    expect(find.text('DapurKos'), findsOneWidget);
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Cari'), findsOneWidget);
    expect(find.text('Favorit'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
  });
}