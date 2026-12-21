class RecipeNoteModel {
  final String id;
  final String userId;
  final String recipeId;
  final String recipeName;
  final String noteText;
  final String updatedAt;

  const RecipeNoteModel({
    required this.id,
    required this.userId,
    required this.recipeId,
    required this.recipeName,
    required this.noteText,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'recipe_id': recipeId,
        'recipe_name': recipeName,
        'note_text': noteText,
        'updated_at': updatedAt,
      };

  factory RecipeNoteModel.fromMap(Map<String, dynamic> map) => RecipeNoteModel(
        id: (map['id'] ?? '').toString(),
        userId: (map['user_id'] ?? '').toString(),
        recipeId: (map['recipe_id'] ?? '').toString(),
        recipeName: (map['recipe_name'] ?? '').toString(),
        noteText: (map['note_text'] ?? '').toString(),
        updatedAt: (map['updated_at'] ?? '').toString(),
      );

  Map<String, dynamic> toFirestore() => toMap();

  factory RecipeNoteModel.fromFirestore(
    Map<String, dynamic> map, {
    String? docId,
  }) {
    final merged = Map<String, dynamic>.from(map);
    if (docId != null && docId.isNotEmpty) {
      merged['id'] = docId;
    }
    return RecipeNoteModel.fromMap(merged);
  }

  RecipeNoteModel copyWith({
    String? id,
    String? userId,
    String? recipeId,
    String? recipeName,
    String? noteText,
    String? updatedAt,
  }) {
    return RecipeNoteModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      recipeId: recipeId ?? this.recipeId,
      recipeName: recipeName ?? this.recipeName,
      noteText: noteText ?? this.noteText,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}