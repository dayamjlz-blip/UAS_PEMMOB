import 'dart:convert';

import 'package:dapur_kos/models/favorite_model.dart';
import 'package:dapur_kos/models/recipe_model.dart';
import 'package:dapur_kos/models/recipe_note_model.dart';
import 'package:dapur_kos/services/api_service.dart';
import 'package:dapur_kos/storage/preferences_helper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Model DapurKos', () {
    test('1. RecipeModel.fromJson mem-parsing bahan dan takaran TheMealDB', () {
      final recipe = RecipeModel.fromJson({
        'idMeal': '52772',
        'strMeal': 'Teriyaki Chicken Casserole',
        'strCategory': 'Chicken',
        'strArea': 'Japanese',
        'strInstructions': 'Masak ayam hingga matang.',
        'strMealThumb': 'https://example.com/meal.jpg',
        'strIngredient1': 'chicken breasts',
        'strMeasure1': '2',
        'strIngredient2': 'soy sauce',
        'strMeasure2': '3/4 cup',
        'strIngredient3': '',
        'strMeasure3': '',
      });

      expect(recipe.id, '52772');
      expect(recipe.name, 'Teriyaki Chicken Casserole');
      expect(recipe.category, 'Chicken');
      expect(recipe.ingredients, ['2 chicken breasts', '3/4 cup soy sauce']);
      expect(recipe.hasFullDetails, isTrue);
    });

    test('2. RecipeModel toCacheMap dan fromCacheMap konsisten', () {
      const original = RecipeModel(
        id: '101',
        name: 'Telur Dadar Kos',
        category: 'Breakfast',
        area: '',
        instructions: '',
        ingredients: [],
        thumbnail: 'https://example.com/telur.jpg',
      );
      final map = original.toCacheMap(
        query: 'telur',
        cachedAt: '2026-12-21T10:00:00Z',
      );
      final restored = RecipeModel.fromCacheMap(map);

      expect(restored.id, '101');
      expect(restored.name, 'Telur Dadar Kos');
      expect(restored.category, 'Breakfast');
      expect(restored.thumbnail, 'https://example.com/telur.jpg');
    });

    test('3. RecipeModel.hasFullDetails false untuk data ringkas filter/cache', () {
      final compact = RecipeModel.fromJson({
        'idMeal': '200',
        'strMeal': 'Sop Ayam',
        'strMealThumb': 'https://example.com/sop.jpg',
      }, fallbackCategory: 'Chicken');

      expect(compact.category, 'Chicken');
      expect(compact.hasFullDetails, isFalse);
    });

    test('4. FavoriteModel konversi fromRecipe, toMap, fromMap, dan toRecipeModel', () {
      const recipe = RecipeModel(
        id: '300',
        name: 'Nasi Goreng',
        category: 'Beef',
        area: 'Indonesian',
        instructions: 'Tumis bumbu lalu masukkan nasi.',
        ingredients: ['1 piring nasi', '1 butir telur'],
        thumbnail: 'https://example.com/nasgor.jpg',
      );

      final fav = FavoriteModel.fromRecipe(recipe, userId: 'uid_A');
      final mapped = FavoriteModel.fromMap(fav.toMap());
      final backToRecipe = mapped.toRecipeModel();

      expect(mapped.userId, 'uid_A');
      expect(mapped.syncStatus, 'pending');
      expect(backToRecipe.ingredients, ['1 piring nasi', '1 butir telur']);
      expect(backToRecipe.instructions, 'Tumis bumbu lalu masukkan nasi.');
    });

    test('5. RecipeNoteModel toMap, fromMap, dan copyWith bekerja benar', () {
      const note = RecipeNoteModel(
        id: 'note_1',
        userId: 'uid_A',
        recipeId: '300',
        recipeName: 'Nasi Goreng',
        noteText: 'Tambahkan kecap manis',
        updatedAt: '2026-12-21T10:00:00Z',
      );

      final updated = RecipeNoteModel.fromMap(
        note.copyWith(noteText: 'Kurangi garam').toMap(),
      );

      expect(updated.id, 'note_1');
      expect(updated.noteText, 'Kurangi garam');
    });
  });

  group('ApiService (MockClient)', () {
    test('6. searchRecipes mengembalikan daftar resep saat HTTP 200', () async {
      final client = MockClient((request) async {
        expect(request.url.path, contains('search.php'));
        return http.Response(
          jsonEncode({
            'meals': [
              {
                'idMeal': '52772',
                'strMeal': 'Teriyaki Chicken',
                'strCategory': 'Chicken',
                'strMealThumb': 'https://example.com/a.jpg',
                'strInstructions': 'Masak',
                'strIngredient1': 'Chicken',
                'strMeasure1': '200g',
              }
            ],
          }),
          200,
        );
      });

      final service = ApiService(client: client);
      final results = await service.searchRecipes('Chicken');

      expect(results.length, 1);
      expect(results.first.name, 'Teriyaki Chicken');
    });

    test('7. searchRecipes mengembalikan list kosong saat meals null', () async {
      final client = MockClient(
        (_) async => http.Response(jsonEncode({'meals': null}), 200),
      );
      final service = ApiService(client: client);
      final results = await service.searchRecipes('menutidakada');

      expect(results, isEmpty);
    });

    test('8. searchRecipes melempar ApiException saat HTTP 500', () async {
      final client = MockClient((_) async => http.Response('error', 500));
      final service = ApiService(client: client);

      await expectLater(
        () => service.searchRecipes('Chicken'),
        throwsA(isA<ApiException>()),
      );
    });

    test('9. submitRecipeProposal mengirim POST dan mengembalikan ID server', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.host, 'jsonplaceholder.typicode.com');
        final decoded = jsonDecode(request.body) as ApiJsonMap;
        expect(decoded['title'], 'Tumis Tahu Hemat');
        return http.Response(
          jsonEncode({'id': 101, 'title': decoded['title']}),
          201,
        );
      });

      final service = ApiService(client: client);
      final response = await service.submitRecipeProposal(
        title: 'Tumis Tahu Hemat',
        category: 'Vegetarian',
        ingredients: 'Tahu, kecap, bawang',
        instructions: 'Goreng tahu lalu tumis.',
      );

      expect(response['id'], 101);
    });

    test('10. searchRecipes menangani timeout dengan ApiException', () async {
      final client = MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 200));
        return http.Response('{}', 200);
      });
      final service = ApiService(
        client: client,
        timeout: const Duration(milliseconds: 40),
      );

      await expectLater(
        () => service.searchRecipes('Chicken'),
        throwsA(isA<ApiException>()),
      );
    });
  });

  group('PreferencesHelper', () {
    test('Menyimpan dan membaca tema, kategori, dan draf usulan', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = PreferencesHelper();

      await prefs.setIsDarkMode(true);
      await prefs.setLastCategory('Seafood');
      await prefs.setLastSearchQuery('shrimp');
      await prefs.addSubmittedDraft({'id': '101', 'title': 'Udang Krispi'});

      expect(await prefs.getIsDarkMode(), isTrue);
      expect(await prefs.getLastCategory(), 'Seafood');
      expect(await prefs.getLastSearchQuery(), 'shrimp');
      final drafts = await prefs.getSubmittedDrafts();
      expect(drafts.length, 1);
      expect(drafts.first['title'], 'Udang Krispi');
    });
  });
}