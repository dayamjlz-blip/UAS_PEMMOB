import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/favorite_model.dart';
import '../models/recipe_model.dart';
import '../models/recipe_note_model.dart';

class DatabaseHelper {
  DatabaseHelper._internal();

  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const String _dbName = 'dapur_kos.db';
  static const int _dbVersion = 1;

  static const String tableFavorites = 'favorites';
  static const String tableSearchCache = 'search_cache';
  static const String tableRecipeNotes = 'recipe_notes';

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
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableFavorites (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        ingredients TEXT NOT NULL,
        instructions TEXT NOT NULL,
        thumbnail TEXT NOT NULL,
        sync_status TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableSearchCache (
        id TEXT PRIMARY KEY,
        query TEXT NOT NULL,
        category TEXT NOT NULL,
        name TEXT NOT NULL,
        thumbnail TEXT NOT NULL,
        cached_at TEXT NOT NULL
      )
    ''');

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

  Future<int> deleteFavorite(String id) async {
    final db = await database;
    return db.delete(
      tableFavorites,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> updateFavoriteSyncStatus(String id, String syncStatus) async {
    final db = await database;
    await db.update(
      tableFavorites,
      {'sync_status': syncStatus},
      where: 'id = ?',
      whereArgs: [id],
    );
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

  // ===== SEARCH CACHE (OFFLINE) =====

  Future<void> cacheSearchResults(
    List<RecipeModel> recipes, {
    required String query,
  }) async {
    if (recipes.isEmpty) return;
    final db = await database;
    final now = DateTime.now().toIso8601String();
    final batch = db.batch();

    for (final recipe in recipes) {
      if (recipe.id.isEmpty) continue;
      batch.insert(
        tableSearchCache,
        recipe.toCacheMap(query: query.trim(), cachedAt: now),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);

    // Simpan maksimal 30 resep terakhir agar database tetap ringan.
    await db.rawDelete('''
      DELETE FROM $tableSearchCache
      WHERE id NOT IN (
        SELECT id FROM $tableSearchCache
        ORDER BY cached_at DESC
        LIMIT 30
      )
    ''');
  }

  Future<List<RecipeModel>> getSearchCache({
    String? query,
    int limit = 20,
  }) async {
    final db = await database;
    final cleanQuery = query?.trim() ?? '';
    final rows = cleanQuery.isEmpty
        ? await db.query(
            tableSearchCache,
            orderBy: 'cached_at DESC',
            limit: limit,
          )
        : await db.query(
            tableSearchCache,
            where: 'LOWER(query) LIKE ? OR LOWER(name) LIKE ? OR LOWER(category) LIKE ?',
            whereArgs: [
              '%${cleanQuery.toLowerCase()}%',
              '%${cleanQuery.toLowerCase()}%',
              '%${cleanQuery.toLowerCase()}%',
            ],
            orderBy: 'cached_at DESC',
            limit: limit,
          );
    return rows.map(RecipeModel.fromCacheMap).toList();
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

  Future<int> deleteNote(String id) async {
    final db = await database;
    return db.delete(
      tableRecipeNotes,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}