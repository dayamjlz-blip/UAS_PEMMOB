import 'dart:convert';

import 'package:dapur_kos/models/recipe_model.dart';
import 'package:dapur_kos/services/api_service.dart';
import 'package:dapur_kos/state/recipe_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_database_helper.dart';

RecipeProvider _makeProvider({
  required FakeDatabaseHelper db,
  required Future<http.Response> Function(http.Request request) handler,
}) => RecipeProvider(
  apiService: ApiService(client: MockClient(handler)),
  dbHelper: db,
  prefetchImages: false,
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    '1. API gagal (HTTP 500): fetchRecipes tetap mengembalikan resep lokal',
    () async {
      final provider = _makeProvider(
        db: FakeDatabaseHelper(),
        handler: (_) async => http.Response('', 500),
      );
      final sample = provider.localRecipes.first;

      final result = await provider.fetchRecipes(query: sample.name);

      expect(result.any((r) => r.id == sample.id), isTrue);
      expect(provider.lastSearchQuery, sample.name);
    },
  );

  test('2. fetchRecipes memfilter resep berdasarkan kategori lokal', () async {
    final provider = _makeProvider(
      db: FakeDatabaseHelper(),
      handler: (_) async => http.Response('', 500),
    );
    final targetCategory = provider.categories.firstWhere((c) => c != 'Semua');

    final result = await provider.fetchRecipes(category: targetCategory);

    expect(result, isNotEmpty);
    expect(
      result.every(
        (r) => r.category.toLowerCase() == targetCategory.toLowerCase(),
      ),
      isTrue,
    );
    expect(provider.lastCategory, targetCategory);
    expect(provider.lastSearchQuery, isEmpty);
  });

  test(
    '3. fetchRecipes dengan kata kunci tidak ada mengembalikan list kosong',
    () async {
      final provider = _makeProvider(
        db: FakeDatabaseHelper(),
        handler: (_) async => http.Response('', 500),
      );

      final result = await provider.fetchRecipes(query: 'zzzz_tidak_ada_resep');

      expect(result, isEmpty);
      expect(provider.lastSearchQuery, 'zzzz_tidak_ada_resep');
    },
  );

  test('4. getRecipeDetail melengkapi data ringkas dari resep lokal', () async {
    final provider = _makeProvider(
      db: FakeDatabaseHelper(),
      handler: (_) async => http.Response('', 500),
    );
    final sample = provider.localRecipes.first;
    final summary = RecipeModel(
      id: sample.id,
      name: sample.name,
      category: sample.category,
      area: '',
      instructions: '',
      ingredients: const [],
      thumbnail: '',
    );

    final detail = await provider.getRecipeDetail(summary);

    expect(detail.id, sample.id);
    expect(detail.ingredients, sample.ingredients);
    expect(detail.instructions, sample.instructions);
  });

  test('5. submitProposal menandai sent=true saat HTTP 201', () async {
    final provider = _makeProvider(
      db: FakeDatabaseHelper(),
      handler: (_) async => http.Response(jsonEncode({'id': 101}), 201),
    );

    final draft = await provider.submitProposal(
      title: 'Nasi Telur Hemat',
      category: 'Sarapan',
      ingredients: 'Nasi, telur, kecap',
      instructions: 'Goreng telur lalu sajikan di atas nasi hangat.',
    );

    expect(draft['sent'], isTrue);
    expect(provider.submittedDrafts.first['sent'], isTrue);
  });

  test(
    '6. submitProposal tetap simpan draf (sent=false) saat HTTP 500',
    () async {
      final provider = _makeProvider(
        db: FakeDatabaseHelper(),
        handler: (_) async => http.Response('', 500),
      );

      final draft = await provider.submitProposal(
        title: 'Mi Tumis Anak Kos',
        category: 'Makan Malam',
        ingredients: 'Mi instan, sawi, telur',
        instructions: 'Rebus mi sebentar lalu tumis bersama sayur dan telur.',
      );

      expect(draft['sent'], isFalse);
      expect(provider.submittedDrafts.first['sent'], isFalse);
    },
  );
}
