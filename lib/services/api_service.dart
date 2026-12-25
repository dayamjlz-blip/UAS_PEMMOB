import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/recipe_model.dart';

typedef ApiJsonMap = Map<String, dynamic>;

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiService {
  static const String _mealDbHost = 'www.themealdb.com';
  static const String _mealDbBasePath = '/api/json/v1/1';
  static const String _submitHost = 'jsonplaceholder.typicode.com';
  static const Duration defaultTimeout = Duration(seconds: 12);

  final http.Client _client;
  final bool _ownsClient;
  final Duration timeout;

  ApiService({http.Client? client, this.timeout = defaultTimeout})
    : _client = client ?? http.Client(),
      _ownsClient = client == null;

  Future<ApiJsonMap> _getJson(Uri uri) async {
    try {
      final response = await _client.get(uri).timeout(timeout);
      if (response.statusCode != 200) {
        throw ApiException(
          'Server mengembalikan kesalahan (HTTP ${response.statusCode}).',
          statusCode: response.statusCode,
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! ApiJsonMap) {
        throw const ApiException('Format respons dari server tidak valid.');
      }
      return decoded;
    } on TimeoutException {
      throw const ApiException(
        'Koneksi timeout. Periksa jaringan internetmu lalu coba lagi.',
      );
    } on SocketException {
      throw const ApiException(
        'Tidak ada koneksi internet. Cek Wi-Fi atau mode pesawat.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Gagal menghubungi server. Periksa koneksi internetmu.',
      );
    } on FormatException {
      throw const ApiException('Respons server tidak dapat dibaca.');
    }
  }

  Future<List<RecipeModel>> searchRecipes(String query) async {
    final uri = Uri.https(_mealDbHost, '$_mealDbBasePath/search.php', {
      's': query.trim(),
    });
    final data = await _getJson(uri);
    final meals = data['meals'];
    if (meals is! List) return [];

    return meals.whereType<ApiJsonMap>().map(RecipeModel.fromJson).toList();
  }

  Future<List<RecipeModel>> getRecipesByCategory(String category) async {
    final cleanCategory = category.trim();
    final uri = Uri.https(_mealDbHost, '$_mealDbBasePath/filter.php', {
      'c': cleanCategory,
    });
    final data = await _getJson(uri);
    final meals = data['meals'];
    if (meals is! List) return [];

    return meals
        .whereType<ApiJsonMap>()
        .map(
          (item) => RecipeModel.fromJson(item, fallbackCategory: cleanCategory),
        )
        .toList();
  }

  Future<RecipeModel?> getRecipeDetail(String id) async {
    final uri = Uri.https(_mealDbHost, '$_mealDbBasePath/lookup.php', {
      'i': id.trim(),
    });
    final data = await _getJson(uri);
    final meals = data['meals'];
    if (meals is! List || meals.isEmpty) return null;

    final first = meals.first;
    if (first is! ApiJsonMap) return null;
    return RecipeModel.fromJson(first);
  }

  Future<List<String>> getCategories() async {
    final uri = Uri.https(_mealDbHost, '$_mealDbBasePath/categories.php');
    final data = await _getJson(uri);
    final categories = data['categories'];
    if (categories is! List) return [];

    return categories
        .whereType<ApiJsonMap>()
        .map((item) => (item['strCategory'] ?? '').toString().trim())
        .where((name) => name.isNotEmpty)
        .toList();
  }

  Future<ApiJsonMap> submitRecipeProposal({
    required String title,
    required String category,
    required String ingredients,
    required String instructions,
  }) async {
    final uri = Uri.https(_submitHost, '/posts');
    final payload = {
      'title': title.trim(),
      'category': category.trim(),
      'ingredients': ingredients.trim(),
      'instructions': instructions.trim(),
      'body':
          'Kategori: ${category.trim()}\n'
          'Bahan:\n${ingredients.trim()}\n'
          'Langkah:\n${instructions.trim()}',
      'userId': 1,
    };

    try {
      final response = await _client
          .post(
            uri,
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
            body: jsonEncode(payload),
          )
          .timeout(timeout);

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ApiException(
          'Gagal mengirim usulan (HTTP ${response.statusCode}).',
          statusCode: response.statusCode,
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is ApiJsonMap) {
        return decoded;
      }
      return {'id': null, 'status': 'submitted'};
    } on TimeoutException {
      throw const ApiException(
        'Pengiriman timeout. Periksa jaringan internetmu lalu coba lagi.',
      );
    } on SocketException {
      throw const ApiException(
        'Tidak ada koneksi internet untuk mengirim usulan resep.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Gagal menghubungi server simulasi. Coba lagi nanti.',
      );
    } on FormatException {
      throw const ApiException('Respons server tidak dapat dibaca.');
    }
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}

Future<int?> fetchIngredientCountById(String id) async {
  try {
    final uri = Uri.parse(
      'https://www.themealdb.com/api/json/v1/1/lookup.php?i=$id',
    );
    final response = await http.get(uri).timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) return null;

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final meals = data['meals'];
    if (meals is! List || meals.isEmpty) return null;

    final meal = meals.first as Map<String, dynamic>;
    int count = 0;
    for (int i = 1; i <= 20; i++) {
      final raw = meal['strIngredient$i'];
      if (raw is String && raw.trim().isNotEmpty) {
        count++;
      }
    }
    return count;
  } catch (_) {
    return null;
  }
}
