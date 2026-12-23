import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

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
  static const List<String> defaultCategories = kosCategories;

  final ApiService apiService;
  final DatabaseHelper dbHelper;
  final PreferencesHelper prefsHelper;
  final FirestoreService? firestoreService;
  final FcmService? fcmService;

  bool _isDarkMode = false;
  String _lastCategory = 'Semua';
  String _lastSearchQuery = '';
  final List<String> _categories = List<String>.from(kosCategories);
  List<RecipeModel> _recentCache = [];
  List<FavoriteModel> _favorites = [];
  List<RecipeNoteModel> _notes = [];
  List<DraftMap> _submittedDrafts = [];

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
  }) : apiService = apiService ?? ApiService(),
       dbHelper = dbHelper ?? DatabaseHelper.instance,
       prefsHelper = prefsHelper ?? PreferencesHelper();

  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;
  String get lastCategory => _lastCategory;
  String get lastSearchQuery => _lastSearchQuery;
  List<String> get categories => _categories;
  List<RecipeModel> get recentCache => _recentCache;
  List<FavoriteModel> get favorites => _favorites;
  List<RecipeNoteModel> get notes => _notes;
  List<DraftMap> get submittedDrafts => _submittedDrafts;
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
      _submittedDrafts = await prefsHelper.getSubmittedDrafts();
    } catch (e) {
      debugPrint('Gagal membaca SharedPreferences: $e');
    }

    await reloadLocalData();
    _safeNotify();
  }

  Future<void> reloadLocalData() async {
    try {
      final uid = _boundUserId ?? 'local_user';
      _recentCache = await dbHelper.getSearchCache(limit: 20);
      _favorites = await dbHelper.getFavorites(userId: uid);
      _notes = await dbHelper.getAllNotes(userId: uid);
      _safeNotify();
    } catch (e) {
      debugPrint('Gagal membaca SQLite lokal: $e');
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
    _safeNotify();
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
      return _withRemote(cleanQuery, searchKosRecipes(cleanQuery));
    }

    final validCategory = _categories.contains(targetCategory)
        ? targetCategory
        : 'Semua';
    _lastCategory = validCategory;
    _lastSearchQuery = '';
    await prefsHelper.setLastCategory(validCategory);
    await prefsHelper.setLastSearchQuery('');

    final local = filterKosRecipesByCategory(validCategory);
    // Kategori berbahasa Indonesia tidak ada di TheMealDB.
    return validCategory == 'Semua' ? _withRemote('', local) : local;
  }

  /// Gabungkan resep lokal dengan hasil GET TheMealDB (offline-first).
  Future<List<RecipeModel>> _withRemote(
    String query,
    List<RecipeModel> local,
  ) async {
    List<RecipeModel> remote;
    try {
      remote = await apiService.searchRecipes(query);
      if (remote.isNotEmpty) {
        try {
          await dbHelper.cacheSearchResults(remote, query: query);
        } catch (e) {
          debugPrint('Gagal menyimpan cache: $e');
        }
      }
    } on ApiException {
      try {
        remote = await dbHelper.getSearchCache(query: query, limit: 30);
      } catch (_) {
        remote = [];
      }
      // Tanpa data sama sekali: biarkan FutureBuilder menampilkan error.
      if (local.isEmpty && remote.isEmpty) rethrow;
    }
    try {
      _recentCache = await dbHelper.getSearchCache(limit: 20);
      _safeNotify();
    } catch (e) {
      debugPrint('Gagal membaca cache: $e');
    }

    final localIds = local.map((r) => r.id).toSet();
    return [...local, ...remote.where((r) => !localIds.contains(r.id))];
  }

  Future<RecipeModel> getRecipeDetail(RecipeModel baseRecipe) async {
    if (baseRecipe.hasFullDetails) return baseRecipe;

    if (baseRecipe.isLocalKos) {
      return findKosRecipeById(baseRecipe.id) ?? baseRecipe;
    }

    final favIndex = _favorites.indexWhere((f) => f.id == baseRecipe.id);
    if (favIndex != -1) {
      final favRecipe = _favorites[favIndex].toRecipeModel();
      if (favRecipe.hasFullDetails) return favRecipe;
    }

    final cached = await dbHelper.getCachedRecipeById(baseRecipe.id);
    if (cached != null && cached.hasFullDetails) return cached;

    try {
      final detail = await apiService.getRecipeDetail(baseRecipe.id);
      if (detail != null) {
        await dbHelper.cacheSearchResults([detail], query: detail.name);
        return detail;
      }
    } catch (_) {
      // Tetap kembalikan data lokal/cache jika sedang offline.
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

    final newFav = FavoriteModel.fromRecipe(
      recipe,
      userId: uid,
      syncStatus: 'pending',
    );
    _favorites = [newFav, ..._favorites.where((item) => item.id != recipe.id)];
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

  Future<DraftMap> submitProposal({
    required String title,
    required String category,
    required String ingredients,
    required String instructions,
  }) async {
    final response = await apiService.submitRecipeProposal(
      title: title,
      category: category,
      ingredients: ingredients,
      instructions: instructions,
    );

    final draft = <String, dynamic>{
      'id': (response['id'] ?? '-').toString(),
      'title': title.trim(),
      'category': category.trim(),
      'ingredients': ingredients.trim(),
      'instructions': instructions.trim(),
      'created_at': DateTime.now().toIso8601String(),
    };

    await prefsHelper.addSubmittedDraft(draft);
    _submittedDrafts = await prefsHelper.getSubmittedDrafts();
    _safeNotify();
    return draft;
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
