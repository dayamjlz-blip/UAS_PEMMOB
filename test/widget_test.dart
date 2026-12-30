import 'dart:convert';

import 'package:dapur_kos/pages/login_page.dart';
import 'package:dapur_kos/pages/main_navigation_page.dart';
import 'package:dapur_kos/pages/register_page.dart';
import 'package:dapur_kos/pages/submit_recipe_page.dart';
import 'package:dapur_kos/services/api_service.dart';
import 'package:dapur_kos/state/auth_provider.dart';
import 'package:dapur_kos/state/recipe_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_database_helper.dart';

Widget _wrapWithProviders(Widget child) {
  final mockApi = ApiService(
    client: MockClient(
      (_) async => http.Response(jsonEncode({'meals': []}), 200),
    ),
  );
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (_) => AuthProvider(firebaseEnabled: false),
      ),
      ChangeNotifierProvider(
        create: (_) => RecipeProvider(
          apiService: mockApi,
          dbHelper: FakeDatabaseHelper(),
          prefetchImages: false,
        ),
      ),
    ],
    child: MaterialApp(home: child),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('1. LoginPage menampilkan validasi saat form kosong', (
    tester,
  ) async {
    await tester.pumpWidget(_wrapWithProviders(const LoginPage()));
    await tester.tap(find.text('Masuk'));
    await tester.pump();

    expect(find.text('Email wajib diisi.'), findsOneWidget);
    expect(find.text('Kata sandi minimal 6 karakter.'), findsOneWidget);
  });

  testWidgets('2. RegisterPage menolak konfirmasi kata sandi berbeda', (
    tester,
  ) async {
    await tester.pumpWidget(_wrapWithProviders(const RegisterPage()));

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Daya');
    await tester.enterText(fields.at(1), 'daya@ith.ac.id');
    await tester.enterText(fields.at(2), '123456');
    await tester.enterText(fields.at(3), '654321');
    await tester.ensureVisible(find.text('Daftar'));
    await tester.tap(find.text('Daftar'));
    await tester.pump();

    expect(find.text('Konfirmasi kata sandi tidak sama.'), findsOneWidget);
  });

  testWidgets('3. SubmitRecipePage memvalidasi field kosong sebelum POST', (
    tester,
  ) async {
    await tester.pumpWidget(_wrapWithProviders(const SubmitRecipePage()));
    await tester.ensureVisible(find.text('Kirim Usulan (POST)'));
    await tester.tap(find.text('Kirim Usulan (POST)'));
    await tester.pump();

    expect(find.text('Nama resep wajib diisi.'), findsOneWidget);
    expect(find.text('Daftar bahan wajib diisi.'), findsOneWidget);
    expect(find.text('Langkah memasak wajib diisi.'), findsOneWidget);
  });

  testWidgets('4. MainNavigationPage merender 4 tab dan bisa berpindah tab', (
    tester,
  ) async {
    await tester.pumpWidget(_wrapWithProviders(const MainNavigationPage()));
    await tester.pump();

    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Cari'), findsOneWidget);
    expect(find.text('Favorit'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);

    await tester.tap(find.text('Favorit'));
    await tester.pump();
    expect(find.text('Belum ada resep favorit'), findsOneWidget);

    await tester.tap(find.text('Profil'));
    await tester.pump();
    expect(find.text('Mode Gelap'), findsOneWidget);
  });
}
