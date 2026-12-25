import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../models/favorite_model.dart';
import '../models/recipe_model.dart';
import '../models/recipe_note_model.dart';
import '../services/api_service.dart';
import '../services/fcm_service.dart';
import '../services/firestore_service.dart';
import '../storage/database_helper.dart';
import '../storage/preferences_helper.dart';

typedef DraftMap = Map<String, dynamic>;

class RecipeProvider extends ChangeNotifier {
  static const int maxSearchCacheItems = 30;

  /// Kategori asli TheMealDB ('Semua' = tanpa filter).
  static const List<String> defaultCategories = [
    'Semua',
    'Chicken',
    'Beef',
    'Seafood',
    'Vegetarian',
    'Pasta',
    'Breakfast',
    'Dessert',
  ];

  final ApiService apiService;
  final DatabaseHelper dbHelper;
  final PreferencesHelper prefsHelper;
  final FirestoreService? firestoreService;
  final FcmService? fcmService;
  final bool _shouldPrefetchImages;

  bool _isDarkMode = false;
  String _lastCategory = 'Semua';
  String _lastSearchQuery = '';
  final List<String> _categories = List<String>.from(defaultCategories);
  List<RecipeModel> _recentCache = [];
  List<FavoriteModel> _favorites = [];
  List<RecipeNoteModel> _notes = [];
  List<DraftMap> _submittedDrafts = [];
  List<DraftMap> _notifications = [];

  final Map<String, int> _ingredientCounts = {};
  final Map<String, String> _queryHints = {};
  final Set<String> _queuedDetailIds = {};
  final Set<String> _loadingDetailIds = {};
  final Set<String> _failedDetailIds = {};
  final Set<String> _prefetchedImageUrls = {};
  bool _isFetchingBatch = false;

  String? _boundUserId;
  bool _isSyncing = false;
  String _syncMessage = 'Mode lokal siap';
  String? _fcmToken;
  String? _lastNotificationTitle;
  String? _lastNotificationBody;
  String? _pendingNotificationBanner;

  StreamSubscription<List<FavoriteModel>>? _favoritesSub;
  StreamSubscription<List<RecipeNoteModel>>? _notesSub;
  bool _isDisposed = false;

  RecipeProvider({
    ApiService? apiService,
    DatabaseHelper? dbHelper,
    PreferencesHelper? prefsHelper,
    this.firestoreService,
    this.fcmService,
    bool? prefetchImages,
  }) : apiService = apiService ?? ApiService(),
       dbHelper = dbHelper ?? DatabaseHelper.instance,
       prefsHelper = prefsHelper ?? PreferencesHelper(),
       _shouldPrefetchImages =
           prefetchImages ??
           (dbHelper == null || identical(dbHelper, DatabaseHelper.instance));

  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;
  String get lastCategory => _lastCategory;
  String get lastSearchQuery => _lastSearchQuery;
  List<String> get categories => _categories;
  List<RecipeModel> get recentCache => _recentCache;
  List<FavoriteModel> get favorites => _favorites;
  List<RecipeNoteModel> get notes => _notes;
  List<DraftMap> get submittedDrafts => _submittedDrafts;
  List<DraftMap> get notifications => _notifications;
  int get unreadCount => _notifications.where((n) => n['read'] != true).length;
  bool get isSyncing => _isSyncing;
  String get syncMessage => _syncMessage;
  String? get fcmToken => _fcmToken;
  String? get lastNotificationTitle => _lastNotificationTitle;
  String? get lastNotificationBody => _lastNotificationBody;
  int get pendingCount =>
      _favorites.where((item) => item.syncStatus != 'synced').length;

  String? consumeNotificationBanner() {
    final text = _pendingNotificationBanner;
    _pendingNotificationBanner = null;
    return text;
  }

  Future<void> init() async {
    try {
      _isDarkMode = await prefsHelper.getIsDarkMode();
      final savedCategory = await prefsHelper.getLastCategory();
      _lastCategory = _categories.contains(savedCategory)
          ? savedCategory
          : 'Semua';
      _lastSearchQuery = await prefsHelper.getLastSearchQuery();
      _notifications = await prefsHelper.getNotifications();
    } catch (e) {
      debugPrint('Gagal membaca SharedPreferences: $e');
    }

    await reloadLocalData();
    _safeNotify();
  }

  Future<void> reloadLocalData() async {
    try {
      _submittedDrafts = await prefsHelper.getSubmittedDrafts(
        uid: _boundUserId,
      );
    } catch (e) {
      debugPrint('Gagal membaca resep buatan: $e');
    }

    try {
      final uid = _boundUserId ?? 'local_user';
      _recentCache = await dbHelper.getSearchCache(limit: maxSearchCacheItems);
      _favorites = await dbHelper.getFavorites(userId: uid);
      _notes = await dbHelper.getAllNotes(userId: uid);
      _seedIngredientCounts();
      _safeNotify();
    } catch (e) {
      debugPrint('Gagal membaca SQLite lokal: $e');
    }
  }

  void _seedIngredientCounts() {
    for (final recipe in _recentCache) {
      if (recipe.ingredients.isNotEmpty) {
        _ingredientCounts[recipe.id] = recipe.ingredients.length;
      }
    }
    for (final fav in _favorites) {
      final recipe = fav.toRecipeModel();
      if (recipe.ingredients.isNotEmpty) {
        _ingredientCounts[fav.id] = recipe.ingredients.length;
      }
    }
  }

  Future<void> _prefetchImage(String url) async {
    if (!_shouldPrefetchImages || _isDisposed) return;
    final clean = url.trim();
    if (!clean.startsWith('http') || _prefetchedImageUrls.contains(clean)) {
      return;
    }
    _prefetchedImageUrls.add(clean);
    try {
      await DefaultCacheManager().downloadFile(clean);
    } catch (_) {
      // Kegagalan cache gambar tidak boleh menghambat penyimpanan detail teks.
    }
  }

  void _queueMissingDetails(Iterable<RecipeModel> recipes) {
    if (_isDisposed) return;
    var added = false;
    for (final recipe in recipes.take(maxSearchCacheItems)) {
      if (recipe.id.isEmpty || recipe.isLocalKos) continue;
      if (recipe.hasCompleteDetails) {
        if (recipe.ingredients.isNotEmpty) {
          _ingredientCounts[recipe.id] = recipe.ingredients.length;
        }
        if (_shouldPrefetchImages) {
          unawaited(_prefetchImage(recipe.thumbnail));
        }
        continue;
      }
      if (!_loadingDetailIds.contains(recipe.id) &&
          !_queuedDetailIds.contains(recipe.id) &&
          !_failedDetailIds.contains(recipe.id)) {
        _queuedDetailIds.add(recipe.id);
        added = true;
      }
    }
    if (added) {
      _scheduleBatchFetch();
    }
  }

  /// Mengembalikan jumlah bahan asli jika sudah tersedia, atau null bila sedang dimuat.
  int? getIngredientCount(RecipeModel recipe) {
    if (recipe.ingredients.isNotEmpty) {
      _ingredientCounts[recipe.id] = recipe.ingredients.length;
      return recipe.ingredients.length;
    }

    final cachedCount = _ingredientCounts[recipe.id];
    if (cachedCount != null) return cachedCount;

    final favIndex = _favorites.indexWhere((f) => f.id == recipe.id);
    if (favIndex != -1) {
      final favRecipe = _favorites[favIndex].toRecipeModel();
      if (favRecipe.ingredients.isNotEmpty) {
        final count = favRecipe.ingredients.length;
        _ingredientCounts[recipe.id] = count;
        return count;
      }
    }

    if (!_isDisposed &&
        !recipe.isLocalKos &&
        !_loadingDetailIds.contains(recipe.id) &&
        !_queuedDetailIds.contains(recipe.id) &&
        !_failedDetailIds.contains(recipe.id)) {
      _queuedDetailIds.add(recipe.id);
      _scheduleBatchFetch();
    }
    return null;
  }

  void _scheduleBatchFetch() {
    if (_isFetchingBatch || _isDisposed) return;
    _isFetchingBatch = true;

    Future.microtask(() async {
      try {
        while (!_isDisposed && _queuedDetailIds.isNotEmpty) {
          // Ambil maksimal 5 resep sekaligus agar cepat & tidak membebani API.
          final batch = _queuedDetailIds.take(5).toList();
          _queuedDetailIds.removeAll(batch);
          _loadingDetailIds.addAll(batch);

          var changed = false;
          await Future.wait(
            batch.map((id) async {
              try {
                // Cek cache SQLite terlebih dahulu (aman untuk mode offline).
                final cached = await dbHelper.getCachedRecipeById(id);
                if (cached != null && cached.hasCompleteDetails) {
                  _ingredientCounts[id] = cached.ingredients.length;
                  _failedDetailIds.remove(id);
                  if (_shouldPrefetchImages) {
                    unawaited(_prefetchImage(cached.thumbnail));
                  }
                  changed = true;
                  return;
                }

                if (cached != null && cached.ingredients.isNotEmpty) {
                  _ingredientCounts[id] = cached.ingredients.length;
                  changed = true;
                }

                final detail = await apiService.getRecipeDetail(id);
                if (detail != null) {
                  if (detail.ingredients.isNotEmpty) {
                    _ingredientCounts[id] = detail.ingredients.length;
                  }
                  _failedDetailIds.remove(id);

                  final hintQuery =
                      _queryHints[id] ??
                      (detail.category.isNotEmpty
                          ? detail.category
                          : detail.name);
                  try {
                    await dbHelper.cacheSearchResults(
                      [detail],
                      query: hintQuery,
                    );
                  } catch (e) {
                    debugPrint('Gagal menyimpan detail ke cache: $e');
                  }

                  await _upgradeFavoriteIfNeeded(detail);

                  if (_shouldPrefetchImages) {
                    unawaited(_prefetchImage(detail.thumbnail));
                  }
                  changed = true;
                } else {
                  _failedDetailIds.add(id);
                }
              } catch (_) {
                _failedDetailIds.add(id);
              } finally {
                _loadingDetailIds.remove(id);
              }
            }),
          );

          if (changed && !_isDisposed) {
            try {
              _recentCache = await dbHelper.getSearchCache(
                limit: maxSearchCacheItems,
              );
              _seedIngredientCounts();
            } catch (e) {
              debugPrint('Gagal menyegarkan cache: $e');
            }
            _safeNotify();
          }
        }
      } finally {
        _isFetchingBatch = false;
      }
    });
  }

  Future<void> _upgradeFavoriteIfNeeded(RecipeModel detail) async {
    final index = _favorites.indexWhere((f) => f.id == detail.id);
    if (index == -1) return;

    final existing = _favorites[index];
    if (existing.toRecipeModel().hasCompleteDetails) return;
    if (!detail.hasFullDetails) return;

    final uid = _boundUserId ?? 'local_user';
    var updated = FavoriteModel.fromRecipe(
      detail,
      userId: uid,
      syncStatus: existing.syncStatus == 'synced'
          ? 'pending'
          : existing.syncStatus,
    );

    _favorites = [
      for (final f in _favorites) f.id == detail.id ? updated : f,
    ];
    try {
      await dbHelper.upsertFavorite(updated);
    } catch (e) {
      debugPrint('Gagal memperbarui detail favorit lokal: $e');
    }

    if (_boundUserId != null && firestoreService != null) {
      try {
        await firestoreService!.upsertFavorite(_boundUserId!, updated);
        await dbHelper.updateFavoriteSyncStatus(
          updated.id,
          'synced',
          userId: uid,
        );
        updated = updated.copyWith(syncStatus: 'synced');
        _favorites = [
          for (final f in _favorites) f.id == detail.id ? updated : f,
        ];
      } catch (_) {
        // Akan disinkronkan saat koneksi kembali tersedia.
      }
    }
  }

  Future<void> _enrichFavoriteInBackground(String recipeId) async {
    if (_isDisposed) return;
    try {
      final detail = await apiService.getRecipeDetail(recipeId);
      if (detail == null || _isDisposed) return;

      final hintQuery =
          _queryHints[recipeId] ??
          (detail.category.isNotEmpty ? detail.category : detail.name);
      await dbHelper.cacheSearchResults([detail], query: hintQuery);
      if (detail.ingredients.isNotEmpty) {
        _ingredientCounts[detail.id] = detail.ingredients.length;
      }
      await _upgradeFavoriteIfNeeded(detail);
      if (_shouldPrefetchImages) {
        unawaited(_prefetchImage(detail.thumbnail));
      }
      _recentCache = await dbHelper.getSearchCache(limit: maxSearchCacheItems);
      _safeNotify();
    } catch (_) {
      // Tetap gunakan data lokal jika sedang offline.
    }
  }

  void bindUser(String? uid) {
    if (_boundUserId == uid) return;
    _boundUserId = uid;
    Future.microtask(() => _applyUserBinding(uid));
  }

  Future<void> _applyUserBinding(String? uid) async {
    await _favoritesSub?.cancel();
    await _notesSub?.cancel();
    _favoritesSub = null;
    _notesSub = null;

    if (uid == null) {
      await fcmService?.cancelListeners();
      _fcmToken = null;
      _syncMessage = 'Belum login (data lokal)';
      await reloadLocalData();
      return;
    }

    if (_isDisposed || _boundUserId != uid) return;

    await reloadLocalData();

    if (firestoreService != null) {
      await syncWithCloud();
      if (_isDisposed || _boundUserId != uid) return;

      _favoritesSub = firestoreService!
          .watchFavorites(uid, serverOnly: true)
          .listen(
            (remoteList) async {
              if (_isDisposed || _boundUserId != uid) return;
              for (final item in remoteList) {
                final localIndex = _favorites.indexWhere(
                  (f) => f.id == item.id,
                );
                final hasPendingLocal =
                    localIndex != -1 &&
                    _favorites[localIndex].syncStatus == 'pending';
                if (!hasPendingLocal) {
                  await dbHelper.upsertFavorite(
                    item.copyWith(userId: uid, syncStatus: 'synced'),
                  );
                }
              }
              // Hapus lokal yang sudah dihapus dari perangkat lain.
              final remoteIds = remoteList.map((f) => f.id).toSet();
              for (final f in await dbHelper.getFavorites(userId: uid)) {
                if (f.syncStatus == 'synced' && !remoteIds.contains(f.id)) {
                  await dbHelper.deleteFavorite(f.id, userId: uid);
                }
              }
              _favorites = await dbHelper.getFavorites(userId: uid);
              _seedIngredientCounts();
              _syncMessage = 'Tersinkronisasi dengan Cloud Firestore';
              _safeNotify();
              if (pendingCount > 0) await syncWithCloud();
            },
            onError: (Object error) {
              _syncMessage = 'Offline / gagal memantau Firestore';
              _safeNotify();
            },
          );

      _notesSub = firestoreService!.watchNotes(uid, serverOnly: true).listen((
        remoteNotes,
      ) async {
        if (_isDisposed || _boundUserId != uid) return;
        for (final note in remoteNotes) {
          await dbHelper.upsertNote(note.copyWith(userId: uid));
        }
        final remoteIds = remoteNotes.map((n) => n.id).toSet();
        for (final n in await dbHelper.getAllNotes(userId: uid)) {
          if (!remoteIds.contains(n.id)) {
            await dbHelper.deleteNote(n.id, userId: uid);
          }
        }
        _notes = await dbHelper.getAllNotes(userId: uid);
        _safeNotify();
      }, onError: (_) {});

      if (fcmService != null) {
        final token = await fcmService!.initializeForUser(
          uid: uid,
          firestoreService: firestoreService!,
          onForegroundMessage: _handleNotification,
          onMessageOpened: _handleNotification,
        );
        if (_isDisposed || _boundUserId != uid) return;
        _fcmToken = token;
        _safeNotify();
      }
    }
  }

  void _handleNotification(RemoteMessage message) {
    final title = message.notification?.title ?? 'Pengingat DapurKos';
    final body =
        message.notification?.body ?? 'Waktunya cek ide menu hemat hari ini!';
    _lastNotificationTitle = title;
    _lastNotificationBody = body;
    _pendingNotificationBanner = '$title: $body';
    _addNotification(message.messageId, title, body, message.data);
    _safeNotify();
  }

  Future<void> _addNotification(
    String? messageId,
    String title,
    String body,
    Map<String, dynamic> data,
  ) async {
    final id = messageId ?? DateTime.now().toIso8601String();
    if (_notifications.any((n) => n['id'] == id)) return;
    _notifications = [
      <String, dynamic>{
        'id': id,
        'title': title,
        'body': body,
        'recipeId': (data['recipeId'] ?? '').toString(),
        'time': DateTime.now().toIso8601String(),
        'read': false,
      },
      ..._notifications,
    ].take(20).toList();
    _safeNotify();
    await prefsHelper.saveNotifications(_notifications);
  }

  Future<void> markNotificationsRead() async {
    if (unreadCount == 0) return;
    _notifications = [
      for (final n in _notifications) {...n, 'read': true},
    ];
    _safeNotify();
    await prefsHelper.saveNotifications(_notifications);
  }

  Future<void> clearNotifications() async {
    _notifications = [];
    _lastNotificationTitle = null;
    _lastNotificationBody = null;
    _safeNotify();
    await prefsHelper.saveNotifications(_notifications);
  }

  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    _safeNotify();
    try {
      await prefsHelper.setIsDarkMode(value);
    } catch (e) {
      debugPrint('Gagal menyimpan tema: $e');
    }
  }

  Future<List<RecipeModel>> fetchRecipes({
    String query = '',
    String category = '',
  }) async {
    final cleanQuery = query.trim();
    final targetCategory = category.trim().isNotEmpty
        ? category.trim()
        : _lastCategory;

    if (cleanQuery.isNotEmpty) {
      _lastSearchQuery = cleanQuery;
      await prefsHelper.setLastSearchQuery(cleanQuery);
      return _fromApi(
        cacheKey: cleanQuery,
        request: () => apiService.searchRecipes(cleanQuery),
      );
    }

    final validCategory = _categories.contains(targetCategory)
        ? targetCategory
        : 'Semua';
    _lastCategory = validCategory;
    _lastSearchQuery = '';
    await prefsHelper.setLastCategory(validCategory);
    await prefsHelper.setLastSearchQuery('');

    final isAll = validCategory == 'Semua';
    return _fromApi(
      cacheKey: isAll ? '' : validCategory,
      request: () => isAll
          ? apiService.searchRecipes('')
          : apiService.getRecipesByCategory(validCategory),
    );
  }

  /// GET dari TheMealDB; jika gagal, pakai cache SQLite (offline-first).
  Future<List<RecipeModel>> _fromApi({
    required String cacheKey,
    required Future<List<RecipeModel>> Function() request,
  }) async {
    List<RecipeModel> results;
    var isOfflineFallback = false;

    try {
      results = await request();
      _failedDetailIds.clear();

      if (cacheKey.isNotEmpty) {
        for (final recipe in results.take(maxSearchCacheItems)) {
          if (recipe.id.isNotEmpty) {
            _queryHints[recipe.id] = cacheKey;
          }
        }
      }

      try {
        await dbHelper.cacheSearchResults(results, query: cacheKey);
      } catch (e) {
        debugPrint('Gagal menyimpan cache: $e');
      }
    } on ApiException {
      isOfflineFallback = true;
      try {
        results = await dbHelper.getSearchCache(
          query: cacheKey,
          limit: maxSearchCacheItems,
        );
      } catch (_) {
        results = [];
      }

      // Pastikan _recentCache tetap terbaru dari SQLite meski query kosong.
      try {
        _recentCache = await dbHelper.getSearchCache(
          limit: maxSearchCacheItems,
        );
        _seedIngredientCounts();
        _safeNotify();
      } catch (e) {
        debugPrint('Gagal membaca cache: $e');
      }

      // Cache juga kosong: biarkan FutureBuilder menampilkan error.
      if (results.isEmpty) rethrow;
    }

    for (final recipe in results) {
      if (recipe.ingredients.isNotEmpty) {
        _ingredientCounts[recipe.id] = recipe.ingredients.length;
      }
    }

    try {
      _recentCache = await dbHelper.getSearchCache(limit: maxSearchCacheItems);
      _seedIngredientCounts();
      _safeNotify();
    } catch (e) {
      debugPrint('Gagal membaca cache: $e');
    }

    // Saat online, langsung lengkapi detail teks & foto cache di background.
    if (!isOfflineFallback) {
      _queueMissingDetails(results);
    }

    return results;
  }

  Future<RecipeModel> getRecipeDetail(RecipeModel baseRecipe) async {
    if (baseRecipe.hasCompleteDetails) {
      if (baseRecipe.ingredients.isNotEmpty) {
        _ingredientCounts[baseRecipe.id] = baseRecipe.ingredients.length;
      }
      if (_shouldPrefetchImages) {
        unawaited(_prefetchImage(baseRecipe.thumbnail));
      }
      return baseRecipe;
    }

    var bestLocal = baseRecipe;

    final favIndex = _favorites.indexWhere((f) => f.id == baseRecipe.id);
    if (favIndex != -1) {
      final favRecipe = _favorites[favIndex].toRecipeModel();
      if (favRecipe.hasCompleteDetails) {
        _ingredientCounts[favRecipe.id] = favRecipe.ingredients.length;
        if (_shouldPrefetchImages) {
          unawaited(_prefetchImage(favRecipe.thumbnail));
        }
        return favRecipe;
      }
      if (favRecipe.hasFullDetails && !bestLocal.hasFullDetails) {
        bestLocal = favRecipe;
      }
    }

    try {
      final cached = await dbHelper.getCachedRecipeById(baseRecipe.id);
      if (cached != null) {
        if (cached.hasCompleteDetails) {
          _ingredientCounts[cached.id] = cached.ingredients.length;
          if (_shouldPrefetchImages) {
            unawaited(_prefetchImage(cached.thumbnail));
          }
          return cached;
        }
        if (cached.hasFullDetails && !bestLocal.hasFullDetails) {
          bestLocal = cached;
        }
      }
    } catch (e) {
      debugPrint('Gagal membaca detail cache: $e');
    }

    if (bestLocal.isLocalKos) {
      return bestLocal;
    }

    try {
      final detail = await apiService.getRecipeDetail(baseRecipe.id);
      if (detail != null) {
        if (detail.ingredients.isNotEmpty) {
          _ingredientCounts[detail.id] = detail.ingredients.length;
          _failedDetailIds.remove(detail.id);
        }
        final hintQuery =
            _queryHints[detail.id] ??
            (detail.category.isNotEmpty ? detail.category : detail.name);
        try {
          await dbHelper.cacheSearchResults([detail], query: hintQuery);
          _recentCache = await dbHelper.getSearchCache(
            limit: maxSearchCacheItems,
          );
        } catch (e) {
          debugPrint('Gagal menyimpan detail ke cache: $e');
        }
        await _upgradeFavoriteIfNeeded(detail);
        if (_shouldPrefetchImages) {
          unawaited(_prefetchImage(detail.thumbnail));
        }
        _safeNotify();
        return detail;
      }
    } catch (_) {
      // Tetap kembalikan data lokal/cache jika sedang offline.
    }
    return bestLocal;
  }

  bool isFavorite(String recipeId) =>
      _favorites.any((item) => item.id == recipeId);

  Future<bool> toggleFavorite(RecipeModel recipe) async {
    final uid = _boundUserId ?? 'local_user';
    final alreadyFavorite = isFavorite(recipe.id);

    if (alreadyFavorite) {
      _favorites = _favorites.where((item) => item.id != recipe.id).toList();
      _safeNotify();
      await dbHelper.deleteFavorite(recipe.id, userId: uid);

      if (_boundUserId != null && firestoreService != null) {
        try {
          await firestoreService!.deleteFavorite(_boundUserId!, recipe.id);
          _syncMessage = 'Tersinkronisasi dengan Cloud Firestore';
        } catch (_) {
          _syncMessage = 'Dihapus lokal (offline)';
        }
        _safeNotify();
      }
      return false;
    }

    var targetRecipe = recipe;
    if (!targetRecipe.hasCompleteDetails) {
      try {
        final cached = await dbHelper.getCachedRecipeById(recipe.id);
        if (cached != null &&
            (cached.hasCompleteDetails ||
                (cached.hasFullDetails && !targetRecipe.hasFullDetails))) {
          targetRecipe = cached;
        }
      } catch (_) {
        // Lanjut simpan objek yang tersedia.
      }
    }

    final newFav = FavoriteModel.fromRecipe(
      targetRecipe,
      userId: uid,
      syncStatus: 'pending',
    );
    _favorites = [newFav, ..._favorites.where((item) => item.id != recipe.id)];
    if (targetRecipe.ingredients.isNotEmpty) {
      _ingredientCounts[targetRecipe.id] = targetRecipe.ingredients.length;
    }
    _safeNotify();
    await dbHelper.upsertFavorite(newFav);

    if (_boundUserId != null && firestoreService != null) {
      try {
        await firestoreService!.upsertFavorite(_boundUserId!, newFav);
        await dbHelper.updateFavoriteSyncStatus(
          newFav.id,
          'synced',
          userId: uid,
        );
        _favorites = _favorites
            .map(
              (f) => f.id == newFav.id ? f.copyWith(syncStatus: 'synced') : f,
            )
            .toList();
        _syncMessage = 'Tersinkronisasi dengan Cloud Firestore';
      } catch (_) {
        _syncMessage = 'Tersimpan lokal (menunggu internet)';
      }
      _safeNotify();
    }

    if (!targetRecipe.hasCompleteDetails && !recipe.isLocalKos) {
      unawaited(_enrichFavoriteInBackground(recipe.id));
    }
    return true;
  }

  /// Stream realtime Firestore untuk StreamBuilder (null jika belum login).
  Stream<List<RecipeNoteModel>>? notesStream() =>
      _boundUserId == null ? null : firestoreService?.watchNotes(_boundUserId!);

  List<RecipeNoteModel> notesForRecipe(String recipeId) =>
      _notes.where((note) => note.recipeId == recipeId).toList();

  Future<void> saveNote({
    String? id,
    required String recipeId,
    required String recipeName,
    required String noteText,
  }) async {
    final uid = _boundUserId ?? 'local_user';
    final note = RecipeNoteModel(
      id: id ?? 'note_${DateTime.now().microsecondsSinceEpoch}',
      userId: uid,
      recipeId: recipeId,
      recipeName: recipeName,
      noteText: noteText.trim(),
      updatedAt: DateTime.now().toIso8601String(),
    );

    _notes = [note, ..._notes.where((n) => n.id != note.id)];
    _safeNotify();
    await dbHelper.upsertNote(note);

    if (_boundUserId != null && firestoreService != null) {
      try {
        await firestoreService!.upsertNote(_boundUserId!, note);
      } catch (_) {
        _syncMessage = 'Catatan tersimpan lokal (offline)';
        _safeNotify();
      }
    }
  }

  Future<void> deleteNote(String noteId) async {
    _notes = _notes.where((note) => note.id != noteId).toList();
    _safeNotify();
    await dbHelper.deleteNote(noteId);

    if (_boundUserId != null && firestoreService != null) {
      try {
        await firestoreService!.deleteNote(_boundUserId!, noteId);
      } catch (_) {
        // Dihapus lokal dulu jika offline.
      }
    }
  }

  Future<void> syncWithCloud() async {
    final uid = _boundUserId;
    if (uid == null || firestoreService == null || _isSyncing) return;

    _isSyncing = true;
    _syncMessage = 'Menyinkronkan data...';
    _safeNotify();

    try {
      final pending = await dbHelper.getPendingFavorites(userId: uid);
      for (final fav in pending) {
        await firestoreService!.upsertFavorite(uid, fav);
        await dbHelper.updateFavoriteSyncStatus(fav.id, 'synced', userId: uid);
      }
      _favorites = await dbHelper.getFavorites(userId: uid);
      _seedIngredientCounts();
      _syncMessage = pending.isEmpty
          ? 'Semua data sudah tersinkron'
          : '${pending.length} favorit berhasil disinkronkan';
    } catch (_) {
      _syncMessage = 'Gagal sinkron (mode offline)';
    } finally {
      _isSyncing = false;
      _safeNotify();
    }
  }

  /// Simpan dulu secara lokal, baru POST. Gagal kirim tidak menghilangkan data.
  Future<DraftMap> submitProposal({
    required String title,
    required String category,
    required String ingredients,
    required String instructions,
  }) async {
    final draft = <String, dynamic>{
      'localId': 'user_${DateTime.now().microsecondsSinceEpoch}',
      'title': title.trim(),
      'category': category.trim(),
      'ingredients': ingredients.trim(),
      'instructions': instructions.trim(),
      'sent': false,
    };
    _submittedDrafts = [draft, ..._submittedDrafts];
    await _saveDrafts();
    return sendDraft(draft);
  }

  Future<DraftMap> sendDraft(DraftMap draft) async {
    var result = draft;
    try {
      await apiService.submitRecipeProposal(
        title: (draft['title'] ?? '').toString(),
        category: (draft['category'] ?? '').toString(),
        ingredients: (draft['ingredients'] ?? '').toString(),
        instructions: (draft['instructions'] ?? '').toString(),
      );
      result = {...draft, 'sent': true};
    } on ApiException {
      // Tetap tersimpan sebagai "belum terkirim".
    }
    _submittedDrafts = [
      for (final d in _submittedDrafts) identical(d, draft) ? result : d,
    ];
    await _saveDrafts();
    return result;
  }

  Future<void> deleteDraft(DraftMap draft) async {
    _submittedDrafts = _submittedDrafts
        .where((d) => !identical(d, draft))
        .toList();
    await _saveDrafts();
  }

  Future<void> _saveDrafts() async {
    _safeNotify();
    await prefsHelper.saveSubmittedDrafts(_submittedDrafts, uid: _boundUserId);
  }

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _queuedDetailIds.clear();
    _favoritesSub?.cancel();
    _notesSub?.cancel();
    apiService.dispose();
    fcmService?.dispose();
    super.dispose();
  }
}