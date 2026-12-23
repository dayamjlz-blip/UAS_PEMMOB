import 'package:dapur_kos/models/recipe_model.dart';
import 'package:dapur_kos/services/api_service.dart';
import 'package:dapur_kos/state/recipe_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_database_helper.dart';

RecipeProvider _offlineProvider(FakeDatabaseHelper db) => RecipeProvider(
      apiService: ApiService(
        client: MockClient((_) async => http.Response('', 500)),
      ),
      dbHelper: db,
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('API gagal: hasil diambil dari cache', () async {
    final db = FakeDatabaseHelper()
      ..cache.add(const RecipeModel(
        id: '1',
        name: 'Chicken Curry',
        category: 'Chicken',
        area: '',
        instructions: '',
        ingredients: [],
        thumbnail: '',
      ));
    final result = await _offlineProvider(db).fetchRecipes(query: 'chicken');
    expect(result.single.name, 'Chicken Curry');
  });

  test('API gagal dan cache kosong: melempar ApiException', () async {
    await expectLater(
      _offlineProvider(FakeDatabaseHelper()).fetchRecipes(query: 'zzzz'),
      throwsA(isA<ApiException>()),
    );
  });
}