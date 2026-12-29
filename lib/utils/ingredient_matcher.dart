import '../models/recipe_model.dart';

class IngredientMatchResult {
  final RecipeModel recipe;
  final List<String> matchedKeywords;
  final List<String> matchedIngredients;
  final List<String> missingIngredients;

  const IngredientMatchResult({
    required this.recipe,
    required this.matchedKeywords,
    required this.matchedIngredients,
    required this.missingIngredients,
  });

  int get totalCount => matchedIngredients.length + missingIngredients.length;

  double get score {
    if (totalCount == 0) return 0;
    return matchedIngredients.length / totalCount;
  }
}

class IngredientMatcher {
  IngredientMatcher._();

  static const Map<String, List<String>> _keywordAliases = {
    'indomie': [
      'indomie',
      'mi instan',
      'mie instan',
      'mi goreng',
      'mie goreng',
      'mi rebus',
      'mie rebus',
      'mi kuah',
      'mie kuah',
    ],
    'mie': [
      'mie',
      'mi instan',
      'mi goreng',
      'mi rebus',
      'mi kuah',
      'indomie',
      'bihun',
    ],
    'mi': [
      'mi instan',
      'mi goreng',
      'mi rebus',
      'mi kuah',
      'mie',
      'indomie',
      'bihun',
    ],
    'telor': ['telor', 'telur'],
    'telur': ['telur', 'telor'],
    'cabe': ['cabe', 'cabai'],
    'cabai': ['cabai', 'cabe'],
  };

  static final RegExp _miWordRegex = RegExp(r'\bmi\b');

  static List<String> parseInput(String raw) {
    return raw
        .toLowerCase()
        .split(RegExp(r'[,;\n]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList();
  }

  static bool _matchesKeyword(String ingredientLower, String keyword) {
    if (keyword == 'mi') {
      if (_miWordRegex.hasMatch(ingredientLower)) return true;
    } else if (ingredientLower.contains(keyword)) {
      return true;
    }

    final aliases = _keywordAliases[keyword];
    if (aliases == null) return false;
    return aliases.any((alias) => ingredientLower.contains(alias));
  }

  static List<IngredientMatchResult> match({
    required List<RecipeModel> recipes,
    required String rawInput,
  }) {
    final keywords = parseInput(rawInput);
    if (keywords.isEmpty) return [];

    final results = <IngredientMatchResult>[];

    for (final recipe in recipes) {
      final matched = <String>[];
      final missing = <String>[];
      final matchedKeywords = <String>{};

      for (final ingredient in recipe.ingredients) {
        final lower = ingredient.toLowerCase();
        var ingredientMatched = false;

        for (final keyword in keywords) {
          if (_matchesKeyword(lower, keyword)) {
            ingredientMatched = true;
            matchedKeywords.add(keyword);
          }
        }

        if (ingredientMatched) {
          matched.add(ingredient);
        } else {
          missing.add(ingredient);
        }
      }

      if (matched.isNotEmpty) {
        results.add(
          IngredientMatchResult(
            recipe: recipe,
            matchedKeywords: matchedKeywords.toList(),
            matchedIngredients: matched,
            missingIngredients: missing,
          ),
        );
      }
    }

    results.sort((a, b) {
      final byKeyword = b.matchedKeywords.length.compareTo(
        a.matchedKeywords.length,
      );
      if (byKeyword != 0) return byKeyword;
      final byMatched = b.matchedIngredients.length.compareTo(
        a.matchedIngredients.length,
      );
      if (byMatched != 0) return byMatched;
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      return a.recipe.estimatedPrice.compareTo(b.recipe.estimatedPrice);
    });

    return results;
  }
}
