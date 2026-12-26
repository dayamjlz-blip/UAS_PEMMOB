import 'package:dapur_kos/models/recipe_model.dart';
import 'package:dapur_kos/storage/database_helper.dart';

class FakeDatabaseHelper implements DatabaseHelper {
  final List<RecipeModel> cache = [];

  @override
  Future<void> cacheSearchResults(
    List<RecipeModel> recipes, {
    required String query,
  }) async {
    cache.addAll(recipes);
  }

  @override
  Future<List<RecipeModel>> getSearchCache({
    String? query,
    int limit = 20,
  }) async => cache.take(limit).toList();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
<<<<<<< HEAD
}
=======
}
>>>>>>> 4e3a9573931f5682a82fb64f573855e691f48e7a
