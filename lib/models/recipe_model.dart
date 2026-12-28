import 'dart:convert';

class RecipeModel {
  final String id;
  final String name;
  final String category;
  final String area;
  final String instructions;
  final List<String> ingredients;
  final String thumbnail;
  final int estimatedPrice;

  const RecipeModel({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.instructions,
    required this.ingredients,
    required this.thumbnail,
    this.estimatedPrice = 0,
  });

  /// True jika salah satu data detail sudah tersedia (dipertahankan untuk kompatibilitas).
  bool get hasFullDetails =>
      instructions.trim().isNotEmpty || ingredients.isNotEmpty;

  /// True jika bahan dan langkah memasak keduanya sudah lengkap untuk mode offline.
  bool get hasCompleteDetails =>
      instructions.trim().isNotEmpty && ingredients.isNotEmpty;

  /// True jika resep berasal dari katalog lokal Indonesia (tidak perlu panggil TheMealDB).
  bool get isLocalKos => id.startsWith('kos_');

  static String _cleanString(dynamic value) {
    if (value == null) return '';
    final text = value.toString().trim();
    return text.toLowerCase() == 'null' ? '' : text;
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value < 0 ? 0 : value;
    if (value is num) return value < 0 ? 0 : value.round();

    final text = value.toString().trim();
    if (text.isEmpty || text.toLowerCase() == 'null') return 0;

    final normalized =
        RegExp(r'^\d{1,3}(\.\d{3})+$').hasMatch(text)
            ? text.replaceAll('.', '')
            : text;
    final direct = num.tryParse(normalized);
    if (direct != null) return direct < 0 ? 0 : direct.round();

    final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digits) ?? 0;
  }

  static List<String> _parseIngredientList(dynamic rawIngredients) {
    final result = <String>[];

    if (rawIngredients is List) {
      for (final item in rawIngredients) {
        final text = _cleanString(item);
        if (text.isNotEmpty) result.add(text);
      }
      return result;
    }

    if (rawIngredients is String) {
      final raw = rawIngredients.trim();
      if (raw.isEmpty || raw.toLowerCase() == 'null') return result;

      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final item in decoded) {
            final text = _cleanString(item);
            if (text.isNotEmpty) result.add(text);
          }
          return result;
        }
        // Antisipasi data JSON yang ter-encode dua kali.
        if (decoded is String) {
          final second = jsonDecode(decoded);
          if (second is List) {
            for (final item in second) {
              final text = _cleanString(item);
              if (text.isNotEmpty) result.add(text);
            }
            return result;
          }
        }
      } catch (_) {
        // Fallback jika ada data cache format lama non-JSON.
        for (final part in raw.split(RegExp(r'[\r\n|]+'))) {
          final text = _cleanString(part);
          if (text.isNotEmpty) result.add(text);
        }
      }
    }

    return result;
  }

  factory RecipeModel.fromJson(
    Map<String, dynamic> json, {
    String fallbackCategory = '',
  }) {
    final parsedIngredients = _parseIngredientList(json['ingredients']);

    if (parsedIngredients.isEmpty) {
      for (var i = 1; i <= 20; i++) {
        final ingredient = _cleanString(json['strIngredient$i']);
        if (ingredient.isEmpty) continue;
        final measure = _cleanString(json['strMeasure$i']);
        parsedIngredients.add(
          measure.isEmpty ? ingredient : '$measure $ingredient',
        );
      }
    }

    final category = _cleanString(json['strCategory'] ?? json['category']);

    return RecipeModel(
      id: _cleanString(json['idMeal'] ?? json['id']),
      name: _cleanString(json['strMeal'] ?? json['name']),
      category: category.isNotEmpty ? category : fallbackCategory,
      area: _cleanString(json['strArea'] ?? json['area']),
      instructions: _cleanString(
        json['strInstructions'] ?? json['instructions'],
      ),
      ingredients: parsedIngredients,
      thumbnail: _cleanString(json['strMealThumb'] ?? json['thumbnail']),
      estimatedPrice: _parseInt(
        json['estimatedPrice'] ?? json['estimated_price'],
      ),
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
    'estimatedPrice': estimatedPrice,
  };

  Map<String, dynamic> toCacheMap({
    required String query,
    String? cachedAt,
  }) => {
    'id': id,
    'query': query,
    'category': category,
    'name': name,
    'area': area,
    'ingredients': jsonEncode(ingredients),
    'instructions': instructions,
    'thumbnail': thumbnail,
    'estimated_price': estimatedPrice,
    'cached_at': cachedAt ?? DateTime.now().toIso8601String(),
  };

  factory RecipeModel.fromCacheMap(Map<String, dynamic> map) {
    return RecipeModel(
      id: _cleanString(map['id']),
      name: _cleanString(map['name']),
      category: _cleanString(map['category']),
      area: _cleanString(map['area']),
      instructions: _cleanString(map['instructions']),
      ingredients: _parseIngredientList(map['ingredients']),
      thumbnail: _cleanString(map['thumbnail']),
      estimatedPrice: _parseInt(
        map['estimated_price'] ?? map['estimatedPrice'],
      ),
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
    int? estimatedPrice,
  }) {
    return RecipeModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      area: area ?? this.area,
      instructions: instructions ?? this.instructions,
      ingredients: ingredients ?? this.ingredients,
      thumbnail: thumbnail ?? this.thumbnail,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
    );
  }
}