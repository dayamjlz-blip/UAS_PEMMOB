import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/favorite_model.dart';
import '../models/recipe_model.dart';
import '../models/recipe_note_model.dart';

class DatabaseHelper {
  DatabaseHelper._internal();

  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const String _dbName = 'dapur_kos.db';
  static const int _dbVersion = 4;
  static const int maxSearchCacheItems = 30;

  static const String tableFavorites = 'favorites';
  static const String tableSearchCache = 'search_cache';
  static const String tableRecipeNotes = 'recipe_notes';

  static const String _createSearchCacheTable = '''
    CREATE TABLE $tableSearchCache (
      id TEXT PRIMARY KEY,
      query TEXT NOT NULL DEFAULT '',
      category TEXT NOT NULL DEFAULT '',
      name TEXT NOT NULL DEFAULT '',
      area TEXT NOT NULL DEFAULT '',
      ingredients TEXT NOT NULL DEFAULT '[]',
      instructions TEXT NOT NULL DEFAULT '',
      thumbnail TEXT NOT NULL DEFAULT '',
      estimated_price INTEGER NOT NULL DEFAULT 0,
      cached_at TEXT NOT NULL
    )
  ''';

  static const String _createFavoritesTable = '''
    CREATE TABLE $tableFavorites (
      id TEXT NOT NULL,
      user_id TEXT NOT NULL,
      name TEXT NOT NULL,
      category TEXT NOT NULL,
      ingredients TEXT NOT NULL,
      instructions TEXT NOT NULL,
      thumbnail TEXT NOT NULL,
      estimated_price INTEGER NOT NULL DEFAULT 0,
      sync_status TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      PRIMARY KEY (id, user_id)
    )
  ''';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, _dbName);

    return openDatabase(
      dbPath,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute(_createFavoritesTable);
    await db.execute(_createSearchCacheTable);
    await db.execute('''
      CREATE TABLE $tableRecipeNotes (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        recipe_id TEXT NOT NULL,
        recipe_name TEXT NOT NULL,
        note_text TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _addColumnIfMissing(
    Database db,
    String table,
    String column,
    String definition,
  ) async {
    final columns = await db.rawQuery('PRAGMA table_info($table)');
    final exists = columns.any((row) => row['name'] == column);
    if (!exists) {
      await db.execute('ALTER TABLE $table ADD COLUMN $column $definition');
    }
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Hanya membuat ulang search_cache; favorites dan recipe_notes tetap aman.
      await db.execute('DROP TABLE IF EXISTS $tableSearchCache');
      await db.execute(_createSearchCacheTable);
    }

    if (oldVersion < 3) {
      await db.execute('ALTER TABLE $tableFavorites RENAME TO favorites_old');
      await db.execute(_createFavoritesTable);
      await db.execute('''
        INSERT INTO $tableFavorites (
          id, user_id, name, category, ingredients, instructions,
          thumbnail, sync_status, updated_at
        )
        SELECT
          id, user_id, name, category, ingredients, instructions,
          thumbnail, sync_status, updated_at
        FROM favorites_old
      ''');
      await db.execute('DROP TABLE favorites_old');
    }

    if (oldVersion < 4) {
      await _addColumnIfMissing(
        db,
        tableFavorites,
        'estimated_price',
        'INTEGER NOT NULL DEFAULT 0',
      );
      await _addColumnIfMissing(
        db,
        tableSearchCache,
        'estimated_price',
        'INTEGER NOT NULL DEFAULT 0',
      );
    }
  }

  // ===== FAVORITES =====

  Future<void> upsertFavorite(FavoriteModel favorite) async {
    final db = await database;
    await db.insert(
      tableFavorites,
      favorite.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<FavoriteModel>> getFavorites({String? userId}) async {
    final db = await database;
    final rows = userId == null
        ? await db.query(tableFavorites, orderBy: 'updated_at DESC')
        : await db.query(
            tableFavorites,
            where: 'user_id = ?',
            whereArgs: [userId],
            orderBy: 'updated_at DESC',
          );
    return rows.map(FavoriteModel.fromMap).toList();
  }

  Future<bool> isFavorite(String id, {String? userId}) async {
    final db = await database;
    final rows = userId == null
        ? await db.query(
            tableFavorites,
            columns: ['id'],
            where: 'id = ?',
            whereArgs: [id],
            limit: 1,
          )
        : await db.query(
            tableFavorites,
            columns: ['id'],
            where: 'id = ? AND user_id = ?',
            whereArgs: [id, userId],
            limit: 1,
          );
    return rows.isNotEmpty;
  }

  Future<int> deleteFavorite(String id, {String? userId}) async {
    final db = await database;
    return userId == null
        ? db.delete(
            tableFavorites,
            where: 'id = ?',
            whereArgs: [id],
          )
        : db.delete(
            tableFavorites,
            where: 'id = ? AND user_id = ?',
            whereArgs: [id, userId],
          );
  }

  Future<void> updateFavoriteSyncStatus(
    String id,
    String syncStatus, {
    String? userId,
  }) async {
    final db = await database;
    if (userId == null) {
      await db.update(
        tableFavorites,
        {'sync_status': syncStatus},
        where: 'id = ?',
        whereArgs: [id],
      );
    } else {
      await db.update(
        tableFavorites,
        {'sync_status': syncStatus},
        where: 'id = ? AND user_id = ?',
        whereArgs: [id, userId],
      );
    }
  }

  Future<List<FavoriteModel>> getPendingFavorites({String? userId}) async {
    final db = await database;
    final rows = userId == null
        ? await db.query(
            tableFavorites,
            where: 'sync_status = ?',
            whereArgs: ['pending'],
            orderBy: 'updated_at ASC',
          )
        : await db.query(
            tableFavorites,
            where: 'sync_status = ? AND user_id = ?',
            whereArgs: ['pending', userId],
            orderBy: 'updated_at ASC',
          );
    return rows.map(FavoriteModel.fromMap).toList();
  }

  // ===== SEARCH CACHE (OFFLINE, MAKS. 30 RESEP) =====

  Future<void> cacheSearchResults(
    List<RecipeModel> recipes, {
    required String query,
  }) async {
    final validRecipes = recipes
        .where((recipe) => recipe.id.isNotEmpty)
        .take(maxSearchCacheItems)
        .toList();
    if (validRecipes.isEmpty) return;

    final db = await database;
    final now = DateTime.now().toIso8601String();
    final cleanQuery = query.trim();

    await db.transaction((txn) async {
      // Masukkan terbalik agar item urutan pertama tetap memiliki rowid terbaru.
      for (final recipe in validRecipes.reversed) {
        final existingRows = await txn.query(
          tableSearchCache,
          where: 'id = ?',
          whereArgs: [recipe.id],
          limit: 1,
        );

        var mergedRecipe = recipe;
        var effectiveQuery = cleanQuery;

        if (existingRows.isNotEmpty) {
          final existing = existingRows.first;
          final old = RecipeModel.fromCacheMap(existing);
          final oldQuery = (existing['query'] ?? '').toString().trim();

          // Pertahankan query lama jika penyimpanan berasal dari detail tanpa kata kunci.
          if (effectiveQuery.isEmpty && oldQuery.isNotEmpty) {
            effectiveQuery = oldQuery;
          }

          // Pertahankan detail lengkap lama jika data baru hanya ringkasan filter.
          mergedRecipe = recipe.copyWith(
            category:
                recipe.category.isNotEmpty ? recipe.category : old.category,
            area: recipe.area.isNotEmpty ? recipe.area : old.area,
            ingredients: recipe.ingredients.isNotEmpty
                ? recipe.ingredients
                : old.ingredients,
            instructions: recipe.instructions.isNotEmpty
                ? recipe.instructions
                : old.instructions,
            thumbnail:
                recipe.thumbnail.isNotEmpty ? recipe.thumbnail : old.thumbnail,
            estimatedPrice: recipe.estimatedPrice > 0
                ? recipe.estimatedPrice
                : old.estimatedPrice,
          );
        }

        await txn.insert(
          tableSearchCache,
          mergedRecipe.toCacheMap(query: effectiveQuery, cachedAt: now),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      // Simpan maksimal 30 resep terakhir agar database tetap ringan.
      await txn.rawDelete('''
        DELETE FROM $tableSearchCache
        WHERE id NOT IN (
          SELECT id FROM $tableSearchCache
          ORDER BY cached_at DESC, rowid DESC
          LIMIT $maxSearchCacheItems
        )
      ''');
    });
  }

  Future<RecipeModel?> getCachedRecipeById(String id) async {
    final db = await database;
    final rows = await db.query(
      tableSearchCache,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return RecipeModel.fromCacheMap(rows.first);
  }

  Future<List<RecipeModel>> getSearchCache({
    String? query,
    int limit = maxSearchCacheItems,
  }) async {
    final db = await database;
    final cleanQuery = query?.trim().toLowerCase() ?? '';
    final effectiveQuery = cleanQuery == 'semua' ? '' : cleanQuery;
    final pattern = '%$effectiveQuery%';

    final rows = effectiveQuery.isEmpty
        ? await db.query(
            tableSearchCache,
            orderBy: 'cached_at DESC, rowid DESC',
            limit: limit,
          )
        : await db.query(
            tableSearchCache,
            where:
                'LOWER(query) LIKE ? OR LOWER(name) LIKE ? OR LOWER(category) LIKE ? OR LOWER(ingredients) LIKE ?',
            whereArgs: [pattern, pattern, pattern, pattern],
            orderBy: 'cached_at DESC, rowid DESC',
            limit: limit,
          );
    return rows.map(RecipeModel.fromCacheMap).toList();
  }

  Future<int> getSearchCacheCount() async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM $tableSearchCache',
    );
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  Future<int> clearSearchCache() async {
    final db = await database;
    return db.delete(tableSearchCache);
  }

  // ===== RECIPE NOTES =====

  Future<void> upsertNote(RecipeNoteModel note) async {
    final db = await database;
    await db.insert(
      tableRecipeNotes,
      note.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<RecipeNoteModel>> getNotesForRecipe(
    String recipeId, {
    String? userId,
  }) async {
    final db = await database;
    final rows = userId == null
        ? await db.query(
            tableRecipeNotes,
            where: 'recipe_id = ?',
            whereArgs: [recipeId],
            orderBy: 'updated_at DESC',
          )
        : await db.query(
            tableRecipeNotes,
            where: 'recipe_id = ? AND user_id = ?',
            whereArgs: [recipeId, userId],
            orderBy: 'updated_at DESC',
          );
    return rows.map(RecipeNoteModel.fromMap).toList();
  }

  Future<List<RecipeNoteModel>> getAllNotes({String? userId}) async {
    final db = await database;
    final rows = userId == null
        ? await db.query(tableRecipeNotes, orderBy: 'updated_at DESC')
        : await db.query(
            tableRecipeNotes,
            where: 'user_id = ?',
            whereArgs: [userId],
            orderBy: 'updated_at DESC',
          );
    return rows.map(RecipeNoteModel.fromMap).toList();
  }

  Future<int> deleteNote(String id, {String? userId}) async {
    final db = await database;
    return userId == null
        ? db.delete(
            tableRecipeNotes,
            where: 'id = ?',
            whereArgs: [id],
          )
        : db.delete(
            tableRecipeNotes,
            where: 'id = ? AND user_id = ?',
            whereArgs: [id, userId],
          );
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}