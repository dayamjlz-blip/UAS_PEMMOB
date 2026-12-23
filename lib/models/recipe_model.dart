import 'dart:convert';

class RecipeModel {
  final String id;
  final String name;
  final String category;
  final String area;
  final String instructions;
  final List<String> ingredients;
  final String thumbnail;

  const RecipeModel({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.instructions,
    required this.ingredients,
    required this.thumbnail,
  });

  /// True jika data berasal dari endpoint detail/search atau resep lokal kos.
  bool get hasFullDetails =>
      instructions.trim().isNotEmpty || ingredients.isNotEmpty;

  /// True jika resep berasal dari katalog lokal Indonesia (tidak perlu panggil TheMealDB).
  bool get isLocalKos => id.startsWith('kos_');

  factory RecipeModel.fromJson(
    Map<String, dynamic> json, {
    String fallbackCategory = '',
  }) {
    final parsedIngredients = <String>[];
    final rawIngredients = json['ingredients'];

    if (rawIngredients is List) {
      for (final item in rawIngredients) {
        final text = item.toString().trim();
        if (text.isNotEmpty) parsedIngredients.add(text);
      }
    } else {
      for (var i = 1; i <= 20; i++) {
        final ingredient = (json['strIngredient$i'] ?? '').toString().trim();
        if (ingredient.isEmpty) continue;
        final measure = (json['strMeasure$i'] ?? '').toString().trim();
        parsedIngredients.add(
          measure.isEmpty ? ingredient : '$measure $ingredient',
        );
      }
    }

    final category = (json['strCategory'] ?? '').toString().trim();

    return RecipeModel(
      id: (json['idMeal'] ?? json['id'] ?? '').toString().trim(),
      name: (json['strMeal'] ?? json['name'] ?? '').toString().trim(),
      category: category.isNotEmpty ? category : fallbackCategory,
      area: (json['strArea'] ?? '').toString().trim(),
      instructions: (json['strInstructions'] ?? '').toString().trim(),
      ingredients: parsedIngredients,
      thumbnail: (json['strMealThumb'] ?? json['thumbnail'] ?? '')
          .toString()
          .trim(),
    );
  }

  Map<String, dynamic> toJson() => {
        'idMeal': id,
        'strMeal': name,
        'strCategory': category,
        'strArea': area,
        'strInstructions': instructions,
        'strMealThumb': thumbnail,
        'ingredients': ingredients,
      };

  Map<String, dynamic> toCacheMap({
    required String query,
    String? cachedAt,
  }) =>
      {
        'id': id,
        'query': query,
        'category': category,
        'name': name,
        'area': area,
        'ingredients': jsonEncode(ingredients),
        'instructions': instructions,
        'thumbnail': thumbnail,
        'cached_at': cachedAt ?? DateTime.now().toIso8601String(),
      };

  factory RecipeModel.fromCacheMap(Map<String, dynamic> map) {
    final parsedIngredients = <String>[];
    final rawIngredients = map['ingredients'];

    if (rawIngredients is List) {
      for (final item in rawIngredients) {
        final text = item.toString().trim();
        if (text.isNotEmpty) parsedIngredients.add(text);
      }
    } else if (rawIngredients is String && rawIngredients.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(rawIngredients.trim());
        if (decoded is List) {
          for (final item in decoded) {
            final text = item.toString().trim();
            if (text.isNotEmpty) parsedIngredients.add(text);
          }
        }
      } catch (_) {
        // Abaikan jika format data lama tidak valid agar aplikasi tidak crash.
      }
    }

    return RecipeModel(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      category: (map['category'] ?? '').toString(),
      area: (map['area'] ?? '').toString(),
      instructions: (map['instructions'] ?? '').toString(),
      ingredients: parsedIngredients,
      thumbnail: (map['thumbnail'] ?? '').toString(),
    );
  }

  RecipeModel copyWith({
    String? id,
    String? name,
    String? category,
    String? area,
    String? instructions,
    List<String>? ingredients,
    String? thumbnail,
  }) {
    return RecipeModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      area: area ?? this.area,
      instructions: instructions ?? this.instructions,
      ingredients: ingredients ?? this.ingredients,
      thumbnail: thumbnail ?? this.thumbnail,
    );
  }
}