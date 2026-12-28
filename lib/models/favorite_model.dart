import 'recipe_model.dart';

class FavoriteModel {
  final String id;
  final String userId;
  final String name;
  final String category;
  final String ingredients;
  final String instructions;
  final String thumbnail;
  final int estimatedPrice;
  final String syncStatus; // 'pending' atau 'synced'
  final String updatedAt;

  const FavoriteModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.category,
    required this.ingredients,
    required this.instructions,
    required this.thumbnail,
    this.estimatedPrice = 0,
    required this.syncStatus,
    required this.updatedAt,
  });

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

  List<String> get ingredientList => ingredients
      .split('\n')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList();

  factory FavoriteModel.fromRecipe(
    RecipeModel recipe, {
    String userId = 'local_user',
    String syncStatus = 'pending',
    String? updatedAt,
  }) {
    return FavoriteModel(
      id: recipe.id,
      userId: userId,
      name: recipe.name,
      category: recipe.category,
      ingredients: recipe.ingredients.join('\n'),
      instructions: recipe.instructions,
      thumbnail: recipe.thumbnail,
      estimatedPrice: recipe.estimatedPrice,
      syncStatus: syncStatus,
      updatedAt: updatedAt ?? DateTime.now().toIso8601String(),
    );
  }

  RecipeModel toRecipeModel() => RecipeModel(
    id: id,
    name: name,
    category: category,
    area: '',
    instructions: instructions,
    ingredients: ingredientList,
    thumbnail: thumbnail,
    estimatedPrice: estimatedPrice,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'user_id': userId,
    'name': name,
    'category': category,
    'ingredients': ingredients,
    'instructions': instructions,
    'thumbnail': thumbnail,
    'estimated_price': estimatedPrice,
    'sync_status': syncStatus,
    'updated_at': updatedAt,
  };

  factory FavoriteModel.fromMap(Map<String, dynamic> map) => FavoriteModel(
    id: (map['id'] ?? '').toString(),
    userId: (map['user_id'] ?? '').toString(),
    name: (map['name'] ?? '').toString(),
    category: (map['category'] ?? '').toString(),
    ingredients: (map['ingredients'] ?? '').toString(),
    instructions: (map['instructions'] ?? '').toString(),
    thumbnail: (map['thumbnail'] ?? '').toString(),
    estimatedPrice: _parseInt(map['estimated_price'] ?? map['estimatedPrice']),
    syncStatus: (map['sync_status'] ?? 'pending').toString(),
    updatedAt: (map['updated_at'] ?? '').toString(),
  );

  Map<String, dynamic> toFirestore() => toMap();

  factory FavoriteModel.fromFirestore(
    Map<String, dynamic> map, {
    String? docId,
  }) {
    final merged = Map<String, dynamic>.from(map);
    if (docId != null && docId.isNotEmpty) {
      merged['id'] = docId;
    }
    return FavoriteModel.fromMap(merged);
  }

  FavoriteModel copyWith({
    String? id,
    String? userId,
    String? name,
    String? category,
    String? ingredients,
    String? instructions,
    String? thumbnail,
    int? estimatedPrice,
    String? syncStatus,
    String? updatedAt,
  }) {
    return FavoriteModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      category: category ?? this.category,
      ingredients: ingredients ?? this.ingredients,
      instructions: instructions ?? this.instructions,
      thumbnail: thumbnail ?? this.thumbnail,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      syncStatus: syncStatus ?? this.syncStatus,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}