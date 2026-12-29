import 'package:dapur_kos/main.dart' as app;
import 'package:dapur_kos/pages/login_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// Helper untuk memproses frame sambil memberi jeda waktu nyata
/// (menghindari timeout pumpAndSettle saat ada loading/animasi).
Future<void> tungguFrame(
  WidgetTester tester, {
  int ulang = 2,
  Duration jeda = const Duration(milliseconds: 300),
}) async {
  for (var i = 0; i < ulang; i++) {
    await tester.pump();
    await Future<void>.delayed(jeda);
  }
  await tester.pump();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('alur utama DapurKos end-to-end', (tester) async {
    app.main();

    // Tunggu splash screen, inisialisasi Firebase, dan AuthGate selesai
    var siap = false;
    for (var i = 0; i < 30; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      await tester.pump();
      if (find.text('Beranda').evaluate().isNotEmpty ||
          find.byType(LoginPage).evaluate().isNotEmpty) {
        siap = true;
        break;
      }
    }

    expect(
      siap,
      isTrue,
      reason: 'Aplikasi belum sampai ke Beranda atau LoginPage dalam 15 detik.',
    );

    // Jika HP belum login, isi akun uji lewat --dart-define saat menjalankan test.
    // Tanpa --dart-define, test tetap memverifikasi tampilan form LoginPage.
    if (find.byType(LoginPage).evaluate().isNotEmpty) {
      const email = String.fromEnvironment('TEST_EMAIL');
      const password = String.fromEnvironment('TEST_PASSWORD');

      expect(find.byType(TextFormField), findsAtLeastNWidgets(2));
      if (email.isEmpty || password.isEmpty) {
        return;
      }

      await tester.enterText(find.byType(TextFormField).at(0), email);
      await tester.enterText(find.byType(TextFormField).at(1), password);

      final tombolElevated = find.byType(ElevatedButton);
      final tombolFilled = find.byType(FilledButton);
      if (tombolElevated.evaluate().isNotEmpty) {
        await tester.tap(tombolElevated.first);
      } else if (tombolFilled.evaluate().isNotEmpty) {
        await tester.tap(tombolFilled.first);
      } else {
        fail('Tombol login (ElevatedButton/FilledButton) tidak ditemukan.');
      }

      var masukBeranda = false;
      for (var i = 0; i < 30; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
        await tester.pump();
        if (find.text('Beranda').evaluate().isNotEmpty) {
          masukBeranda = true;
          break;
        }
      }
      expect(masukBeranda, isTrue, reason: 'Gagal masuk ke Beranda.');
    }

    // 1. Verifikasi tab Beranda
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Cari Resep Sekarang'), findsOneWidget);

    // 2. Pindah ke tab Cari dan uji pencarian "arepa"
    await tester.tap(find.text('Cari'));
    await tungguFrame(tester);
    expect(find.text('Cari Resep'), findsOneWidget);

    final inputCari = find.byType(TextField);
    if (inputCari.evaluate().isNotEmpty) {
      await tester.enterText(inputCari.first, 'arepa');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tungguFrame(
        tester,
        ulang: 6,
        jeda: const Duration(milliseconds: 500),
      );
    }

    // 3. Pindah ke tab Favorit
    await tester.tap(find.text('Favorit'));
    await tungguFrame(tester);
    expect(find.text('Resep Favorit'), findsOneWidget);

    // 4. Pindah ke tab Profil
    await tester.tap(find.text('Profil'));
    await tungguFrame(tester);
    expect(find.text('Profil'), findsWidgets);

    // 5. Kembali ke tab Beranda
    await tester.tap(find.text('Beranda'));
    await tungguFrame(tester);
    expect(find.text('Kategori Populer'), findsOneWidget);
  });
}
