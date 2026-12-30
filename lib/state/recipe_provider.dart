import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../data/kos_recipes_data.dart';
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

  final ApiService apiService;
  final DatabaseHelper dbHelper;
  final PreferencesHelper prefsHelper;
  final FirestoreService? firestoreService;
  final FcmService? fcmService;
  final bool _shouldPrefetchImages;

  bool _isDarkMode = false;
  String _lastCategory = 'Semua';
  String _lastSearchQuery = '';
  final List<String> _categories = ['Semua'];
  List<RecipeModel> _recentCache = [];
  List<FavoriteModel> _favorites = [];
  List<RecipeNoteModel> _notes = [];
  List<DraftMap> _submittedDrafts = [];
  List<DraftMap> _notifications = [];

  final Map<String, int> _ingredientCounts = {};
  final Set<String> _prefetchedImageUrls = {};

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
           (dbHelper == null || identical(dbHelper, DatabaseHelper.instance)) {
    _refreshCategoriesFromLocal();
  }

  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;
  String get lastCategory => _lastCategory;
  String get lastSearchQuery => _lastSearchQuery;
  List<String> get categories => List.unmodifiable(_categories);
  List<RecipeModel> get localRecipes => kosIndonesianRecipes;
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

  void _refreshCategoriesFromLocal() {
    final dynamicCategories =
        kosIndonesianRecipes
            .map((r) => r.category.trim())
            .where((c) => c.isNotEmpty)
            .toSet()
            .toList()
          ..sort();

    _categories
      ..clear()
      ..add('Semua')
      ..addAll(dynamicCategories);

    if (!_categories.contains(_lastCategory)) {
      _lastCategory = 'Semua';
    }
  }

  bool _isSameDraft(DraftMap a, DraftMap b) {
    final idA = a['localId'];
    final idB = b['localId'];
    if (idA != null && idB != null) {
      return idA == idB;
    }
    return identical(a, b);
  }

  String? consumeNotificationBanner() {
    final text = _pendingNotificationBanner;
    _pendingNotificationBanner = null;
    return text;
  }

  Future<void> init() async {
    _refreshCategoriesFromLocal();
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
    _refreshCategoriesFromLocal();

    try {
      _submittedDrafts = await prefsHelper.getSubmittedDrafts(
        uid: _boundUserId,
      );
    } catch (e) {
      debugPrint('Gagal membaca resep buatan: $e');
    }

    try {
      final uid = _boundUserId ?? 'local_user';

      // Bersihkan sisa cache lama non-lokal (TheMealDB) agar tidak muncul lagi.
      final db = await dbHelper.database;
      await db.delete(
        DatabaseHelper.tableSearchCache,
        where: "id NOT LIKE 'kos_%'",
      );

      // Pastikan seluruh resep lokal selalu tersimpan di cache offline SQLite.
      await dbHelper.cacheSearchResults(kosIndonesianRecipes, query: '');

      _recentCache = await dbHelper.getSearchCache(limit: maxSearchCacheItems);
      _favorites = await dbHelper.getFavorites(userId: uid);
      _notes = await dbHelper.getAllNotes(userId: uid);
      _seedIngredientCounts();
      _safeNotify();
    } catch (e) {
      debugPrint('Gagal membaca SQLite lokal: $e');
      _recentCache = List<RecipeModel>.from(kosIndonesianRecipes);
      _seedIngredientCounts();
      _safeNotify();
    }
  }

  void _seedIngredientCounts() {
    for (final recipe in kosIndonesianRecipes) {
      if (recipe.ingredients.isNotEmpty) {
        _ingredientCounts[recipe.id] = recipe.ingredients.length;
      }
    }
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
    } catch (e) {
      debugPrint('Prefetch gambar dilewati ($clean): $e');
    }
  }

  int? getIngredientCount(RecipeModel recipe) {
    if (recipe.ingredients.isNotEmpty) {
      _ingredientCounts[recipe.id] = recipe.ingredients.length;
      return recipe.ingredients.length;
    }
    return _ingredientCounts[recipe.id];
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
              try {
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
              } catch (e) {
                debugPrint('Gagal menyelaraskan cache favorit lokal: $e');
              }
            },
            onError: (Object error) {
              debugPrint('Gagal memantau favorit Firestore: $error');
              _syncMessage = 'Offline / gagal memantau Firestore';
              _safeNotify();
            },
          );

      _notesSub = firestoreService!
          .watchNotes(uid, serverOnly: true)
          .listen(
            (remoteNotes) async {
              if (_isDisposed || _boundUserId != uid) return;
              try {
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
              } catch (e) {
                debugPrint('Gagal menyelaraskan cache catatan lokal: $e');
              }
            },
            onError: (Object error) {
              debugPrint('Gagal memantau catatan Firestore: $error');
            },
          );

      if (fcmService != null) {
        try {
          final token = await fcmService!.initializeForUser(
            uid: uid,
            firestoreService: firestoreService!,
            onForegroundMessage: _handleNotification,
            onMessageOpened: _handleNotification,
          );
          if (_isDisposed || _boundUserId != uid) return;
          _fcmToken = token;
          _safeNotify();
        } catch (e) {
          debugPrint('Gagal menginisialisasi FCM: $e');
        }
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
    unawaited(_addNotification(message.messageId, title, body, message.data));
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
    try {
      await prefsHelper.saveNotifications(_notifications);
    } catch (e) {
      debugPrint('Gagal menyimpan notifikasi: $e');
    }
  }

  Future<void> markNotificationsRead() async {
    if (unreadCount == 0) return;
    _notifications = [
      for (final n in _notifications) {...n, 'read': true},
    ];
    _safeNotify();
    try {
      await prefsHelper.saveNotifications(_notifications);
    } catch (e) {
      debugPrint('Gagal memperbarui status notifikasi: $e');
    }
  }

  Future<void> clearNotifications() async {
    _notifications = [];
    _lastNotificationTitle = null;
    _lastNotificationBody = null;
    _safeNotify();
    try {
      await prefsHelper.saveNotifications(_notifications);
    } catch (e) {
      debugPrint('Gagal menghapus notifikasi: $e');
    }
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

  /// Pencarian & filter murni dari resep lokal DapurKos (tanpa TheMealDB).
  Future<List<RecipeModel>> fetchRecipes({
    String query = '',
    String category = '',
  }) async {
    _refreshCategoriesFromLocal();
    final cleanQuery = query.trim();
    final targetCategory = category.trim().isNotEmpty
        ? category.trim()
        : _lastCategory;

    if (cleanQuery.isNotEmpty) {
      _lastSearchQuery = cleanQuery;
      try {
        await prefsHelper.setLastSearchQuery(cleanQuery);
      } catch (e) {
        debugPrint('Gagal menyimpan kata kunci pencarian: $e');
      }
    } else {
      final validCategory = _categories.contains(targetCategory)
          ? targetCategory
          : 'Semua';
      _lastCategory = validCategory;
      _lastSearchQuery = '';
      try {
        await prefsHelper.setLastCategory(validCategory);
        await prefsHelper.setLastSearchQuery('');
      } catch (e) {
        debugPrint('Gagal menyimpan preferensi filter: $e');
      }
    }

    final lowerQuery = cleanQuery.toLowerCase();
    final filtered = kosIndonesianRecipes.where((recipe) {
      final matchCategory =
          _lastCategory == 'Semua' ||
          lowerQuery.isNotEmpty ||
          recipe.category.toLowerCase() == _lastCategory.toLowerCase();

      if (!matchCategory) return false;
      if (lowerQuery.isEmpty) return true;

      final inName = recipe.name.toLowerCase().contains(lowerQuery);
      final inCategory = recipe.category.toLowerCase().contains(lowerQuery);
      final inIngredients = recipe.ingredients.any(
        (item) => item.toLowerCase().contains(lowerQuery),
      );
      return inName || inCategory || inIngredients;
    }).toList();

    try {
      if (filtered.isNotEmpty) {
        await dbHelper.cacheSearchResults(filtered, query: cleanQuery);
      }
      _recentCache = await dbHelper.getSearchCache(limit: maxSearchCacheItems);
    } catch (e) {
      debugPrint('Gagal memperbarui cache lokal: $e');
      _recentCache = filtered.isNotEmpty ? filtered : kosIndonesianRecipes;
    }

    _seedIngredientCounts();
    _safeNotify();
    return filtered;
  }

  Future<RecipeModel> getRecipeDetail(RecipeModel baseRecipe) async {
    if (baseRecipe.hasCompleteDetails) {
      if (baseRecipe.ingredients.isNotEmpty) {
        _ingredientCounts[baseRecipe.id] = baseRecipe.ingredients.length;
      }
      return baseRecipe;
    }

    final localMatch = kosIndonesianRecipes.where((r) => r.id == baseRecipe.id);
    if (localMatch.isNotEmpty) {
      final match = localMatch.first;
      if (match.ingredients.isNotEmpty) {
        _ingredientCounts[match.id] = match.ingredients.length;
      }
      return match;
    }

    try {
      final cached = await dbHelper.getCachedRecipeById(baseRecipe.id);
      if (cached != null && cached.hasCompleteDetails) {
        if (_shouldPrefetchImages) {
          unawaited(_prefetchImage(cached.thumbnail));
        }
        return cached;
      }
    } catch (e) {
      debugPrint('Gagal membaca detail resep dari cache lokal: $e');
    }

    return baseRecipe;
  }

  bool isFavorite(String recipeId) =>
      _favorites.any((item) => item.id == recipeId);

  Future<bool> toggleFavorite(RecipeModel recipe) async {
    final uid = _boundUserId ?? 'local_user';
    final alreadyFavorite = isFavorite(recipe.id);

    if (alreadyFavorite) {
      _favorites = _favorites.where((item) => item.id != recipe.id).toList();
      _safeNotify();
      try {
        await dbHelper.deleteFavorite(recipe.id, userId: uid);
      } catch (e) {
        debugPrint('Gagal menghapus favorit lokal: $e');
      }

      if (_boundUserId != null && firestoreService != null) {
        try {
          await firestoreService!.deleteFavorite(_boundUserId!, recipe.id);
          _syncMessage = 'Tersinkronisasi dengan Cloud Firestore';
        } catch (e) {
          debugPrint('Gagal menghapus favorit di Firestore: $e');
          _syncMessage = 'Dihapus lokal (offline)';
        }
        _safeNotify();
      }
      return false;
    }

    final newFav = FavoriteModel.fromRecipe(
      recipe,
      userId: uid,
      syncStatus: 'pending',
    );
    _favorites = [newFav, ..._favorites.where((item) => item.id != recipe.id)];
    if (recipe.ingredients.isNotEmpty) {
      _ingredientCounts[recipe.id] = recipe.ingredients.length;
    }
    _safeNotify();
    try {
      await dbHelper.upsertFavorite(newFav);
    } catch (e) {
      debugPrint('Gagal menyimpan favorit lokal: $e');
    }

    if (_boundUserId != null && firestoreService != null) {
      try {
        await firestoreService!.upsertFavorite(_boundUserId!, newFav);
        try {
          await dbHelper.updateFavoriteSyncStatus(
            newFav.id,
            'synced',
            userId: uid,
          );
        } catch (e) {
          debugPrint('Gagal memperbarui status sinkron favorit lokal: $e');
        }
        _favorites = _favorites
            .map(
              (f) => f.id == newFav.id ? f.copyWith(syncStatus: 'synced') : f,
            )
            .toList();
        _syncMessage = 'Tersinkronisasi dengan Cloud Firestore';
      } catch (e) {
        debugPrint('Gagal menyinkronkan favorit ke Firestore: $e');
        _syncMessage = 'Tersimpan lokal (menunggu internet)';
      }
      _safeNotify();
    }
    return true;
  }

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
    try {
      await dbHelper.upsertNote(note);
    } catch (e) {
      debugPrint('Gagal menyimpan catatan lokal: $e');
    }

    if (_boundUserId != null && firestoreService != null) {
      try {
        await firestoreService!.upsertNote(_boundUserId!, note);
      } catch (e) {
        debugPrint('Gagal menyimpan catatan ke Firestore: $e');
        _syncMessage = 'Catatan tersimpan lokal (offline)';
        _safeNotify();
      }
    }
  }

  Future<void> deleteNote(String noteId) async {
    final uid = _boundUserId ?? 'local_user';
    _notes = _notes.where((note) => note.id != noteId).toList();
    _safeNotify();
    try {
      await dbHelper.deleteNote(noteId, userId: uid);
    } catch (e) {
      debugPrint('Gagal menghapus catatan lokal: $e');
    }

    if (_boundUserId != null && firestoreService != null) {
      try {
        await firestoreService!.deleteNote(_boundUserId!, noteId);
      } catch (e) {
        debugPrint('Gagal menghapus catatan di Firestore: $e');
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
    } catch (e) {
      debugPrint('Gagal sinkron ke Cloud Firestore: $e');
      _syncMessage = 'Gagal sinkron (mode offline)';
    } finally {
      _isSyncing = false;
      _safeNotify();
    }
  }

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
    } on ApiException catch (e) {
      debugPrint('Gagal mengirim usulan resep ke server: $e');
    }
    _submittedDrafts = [
      for (final d in _submittedDrafts) _isSameDraft(d, draft) ? result : d,
    ];
    await _saveDrafts();
    return result;
  }

  Future<void> deleteDraft(DraftMap draft) async {
    _submittedDrafts = _submittedDrafts
        .where((d) => !_isSameDraft(d, draft))
        .toList();
    await _saveDrafts();
  }

  Future<void> _saveDrafts() async {
    _safeNotify();
    try {
      await prefsHelper.saveSubmittedDrafts(
        _submittedDrafts,
        uid: _boundUserId,
      );
    } catch (e) {
      debugPrint('Gagal menyimpan draf usulan resep: $e');
    }
  }

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _favoritesSub?.cancel();
    _notesSub?.cancel();
    apiService.dispose();
    fcmService?.dispose();
    super.dispose();
  }
}
