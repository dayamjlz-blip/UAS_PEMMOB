import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/favorite_model.dart';
import '../models/recipe_note_model.dart';

typedef FirestoreMap = Map<String, dynamic>;

class FirestoreService {
  static const Duration _writeTimeout = Duration(seconds: 5);
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  DocumentReference<FirestoreMap> _userDoc(String uid) =>
      _db.collection('users').doc(uid);

  CollectionReference<FirestoreMap> _favoritesCol(String uid) =>
      _userDoc(uid).collection('favorites');

  CollectionReference<FirestoreMap> _notesCol(String uid) =>
      _userDoc(uid).collection('recipe_notes');

  CollectionReference<FirestoreMap> _tokensCol(String uid) =>
      _userDoc(uid).collection('fcm_tokens');

  Future<void> saveUserProfile({
    required String uid,
    required String name,
    required String email,
  }) async {
    await _userDoc(uid).set(
      {
        'uid': uid,
        'name': name.trim(),
        'email': email.trim(),
        'updated_at': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<FirestoreMap?> getUserProfile(String uid) async {
    final doc = await _userDoc(uid).get();
    if (!doc.exists) return null;
    return doc.data();
  }

  // ===== FAVORITES (users/{uid}/favorites/{recipeId}) =====

  Stream<List<FavoriteModel>> watchFavorites(String uid,
    {bool serverOnly = false}) {
  return _favoritesCol(uid)
      .orderBy('updated_at', descending: true)
      .snapshots(includeMetadataChanges: serverOnly)
      .where((snap) => !serverOnly || !snap.metadata.isFromCache)
      .map(
        (snap) => snap.docs
            .map((doc) =>
                FavoriteModel.fromFirestore(doc.data(), docId: doc.id))
            .toList(),
      );
}

  Future<void> upsertFavorite(String uid, FavoriteModel favorite) async {
    final data = favorite.copyWith(userId: uid, syncStatus: 'synced').toFirestore();
    await _favoritesCol(uid).doc(favorite.id).set(data, SetOptions(merge: true)) .timeout(_writeTimeout);
  }

  Future<void> deleteFavorite(String uid, String recipeId) async {
    await _favoritesCol(uid).doc(recipeId).delete().timeout(_writeTimeout);
  }

  // ===== RECIPE NOTES (users/{uid}/recipe_notes/{noteId}) =====

 Stream<List<RecipeNoteModel>> watchNotes(String uid,
    {bool serverOnly = false}) {
  return _notesCol(uid)
      .orderBy('updated_at', descending: true)
      .snapshots(includeMetadataChanges: serverOnly)
      .where((snap) => !serverOnly || !snap.metadata.isFromCache)
      .map(
        (snap) => snap.docs
            .map((doc) =>
                RecipeNoteModel.fromFirestore(doc.data(), docId: doc.id))
            .toList(),
      );
}

  Future<void> upsertNote(String uid, RecipeNoteModel note) async {
    final data = note.copyWith(userId: uid).toFirestore();
    await _notesCol(uid).doc(note.id).set(data, SetOptions(merge: true)) .timeout( _writeTimeout);
  }

  Future<void> deleteNote(String uid, String noteId) async {
    await _notesCol(uid).doc(noteId).delete().timeout( _writeTimeout);
  }

  // ===== FCM TOKENS (users/{uid}/fcm_tokens/{tokenId}) =====

  Future<void> saveFcmToken({
    required String uid,
    required String token,
  }) async {
    final safeId = token.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    await _tokensCol(uid).doc(safeId).set(
      {
        'token': token,
        'platform': 'android',
        'updated_at': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }
}