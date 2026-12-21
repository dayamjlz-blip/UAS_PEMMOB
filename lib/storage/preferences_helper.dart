import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

typedef JsonMap = Map<String, dynamic>;

class PreferencesHelper {
  static const String keyThemeMode = 'theme_mode';
  static const String keyLastCategory = 'last_category';
  static const String keyLastSearchQuery = 'last_search_query';
  static const String keySubmittedDrafts = 'submitted_recipe_drafts';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<bool> getIsDarkMode() async {
    final prefs = await _prefs;
    return prefs.getBool(keyThemeMode) ?? false;
  }

  Future<void> setIsDarkMode(bool isDark) async {
    final prefs = await _prefs;
    await prefs.setBool(keyThemeMode, isDark);
  }

  Future<String> getLastCategory() async {
    final prefs = await _prefs;
    return prefs.getString(keyLastCategory) ?? 'Chicken';
  }

  Future<void> setLastCategory(String category) async {
    final prefs = await _prefs;
    await prefs.setString(keyLastCategory, category.trim());
  }

  Future<String> getLastSearchQuery() async {
    final prefs = await _prefs;
    return prefs.getString(keyLastSearchQuery) ?? '';
  }

  Future<void> setLastSearchQuery(String query) async {
    final prefs = await _prefs;
    await prefs.setString(keyLastSearchQuery, query.trim());
  }

  Future<List<JsonMap>> getSubmittedDrafts() async {
    final prefs = await _prefs;
    final raw = prefs.getString(keySubmittedDrafts);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded.whereType<JsonMap>().toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> addSubmittedDraft(JsonMap draft) async {
    final prefs = await _prefs;
    final current = await getSubmittedDrafts();
    final updated = [draft, ...current].take(20).toList();
    await prefs.setString(keySubmittedDrafts, jsonEncode(updated));
  }
}