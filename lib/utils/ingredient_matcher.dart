import '../models/recipe_model.dart';

class IngredientMatchResult {
  final RecipeModel recipe;
  final List<String> matched;
  final List<String> missing;
  final int matchPercent;

  const IngredientMatchResult({
    required this.recipe,
    required this.matched,
    required this.missing,
    required this.matchPercent,
  });

  int get matchedCount => matched.length;
  int get totalCount => matched.length + missing.length;
  bool get isComplete => missing.isEmpty && matched.isNotEmpty;
}

class IngredientMatcher {
  /// Chip pilihan cepat di kartu "Cek Bahan di Kos".
  static const List<String> quickIngredients = [
    'Nasi',
    'Telur',
    'Indomie',
    'Tahu',
    'Tempe',
    'Kangkung',
    'Sosis',
    'Ayam',
    'Kentang',
    'Bihun',
  ];

  /// Alias bahasa sehari-hari anak kos + istilah umum bahan TheMealDB.
  static const Map<String, List<String>> _aliases = {
    'indomie': [
      'indomie',
      'mi instan',
      'mie instan',
      'mi goreng',
      'mie goreng',
      'mi telur',
      'mie telur',
      'mi',
      'mie',
    ],
    'mi': ['mi', 'mie', 'indomie', 'mi instan', 'mie instan'],
    'mie': ['mie', 'mi', 'indomie', 'mi instan', 'mie instan'],
    'telur': ['telur', 'telor', 'egg', 'eggs'],
    'telor': ['telor', 'telur', 'egg', 'eggs'],
    'nasi': ['nasi', 'rice'],
    'ayam': ['ayam', 'chicken'],
    'bawang': ['bawang', 'bawang merah', 'bawang putih', 'daun bawang'],
    'tahu': ['tahu', 'tofu'],
    'tempe': ['tempe'],
    'kangkung': ['kangkung'],
    'sosis': ['sosis', 'sausage'],
    'kentang': ['kentang', 'potato'],
    'bihun': ['bihun'],
    'bakso': ['bakso'],
    'teri': ['teri', 'ikan teri'],
    'cabai': ['cabai', 'cabe', 'rawit'],
    'cabe': ['cabe', 'cabai', 'rawit'],
    'kecap': ['kecap', 'kecap manis'],
  };

  /// Memecah input seperti "nasi, telur, indomie" menjadi daftar kata unik.
  static List<String> parseUserIngredients(String raw) {
    return raw
        .split(RegExp(r'[,;\n]+'))
        .map((e) => e.trim().toLowerCase())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList();
  }

  static bool _matchesOwnedTerms(String ingredient, List<String> userTerms) {
    final normalized = ingredient.toLowerCase();

    for (final term in userTerms) {
      final candidates = <String>{
        term,
        ...(_aliases[term] ?? const []),
      };

      for (final word in candidates) {
        // Word boundary agar "mi" tidak salah cocok dengan "minyak" atau "tumis".
        final pattern = RegExp(r'\b' + RegExp.escape(word) + r'\b');
        if (pattern.hasMatch(normalized)) {
          return true;
        }
      }
    }
    return false;
  }

  /// Menghitung skor kecocokan resep terhadap bahan yang dimiliki user.
  static List<IngredientMatchResult> recommend({
    required List<RecipeModel> recipes,
    required List<String> ownedIngredients,
  }) {
    final cleanTerms = ownedIngredients
        .map((e) => e.trim().toLowerCase())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList();

    if (cleanTerms.isEmpty) return const [];

    final results = <IngredientMatchResult>[];

    for (final recipe in recipes) {
      final cleanedIngredients = recipe.ingredients
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      if (cleanedIngredients.isEmpty) continue;

      final matched = <String>[];
      final missing = <String>[];

      for (final item in cleanedIngredients) {
        if (_matchesOwnedTerms(item, cleanTerms)) {
          matched.add(item);
        } else {
          missing.add(item);
        }
      }

      if (matched.isEmpty) continue;

      final percent =
          ((matched.length / cleanedIngredients.length) * 100).round();

      results.add(
        IngredientMatchResult(
          recipe: recipe,
          matched: matched,
          missing: missing,
          matchPercent: percent,
        ),
      );
    }

    // Urutan: persentase tertinggi -> jumlah bahan cocok terbanyak
    // -> bahan kurang paling sedikit -> harga termurah.
    results.sort((a, b) {
      final byPercent = b.matchPercent.compareTo(a.matchPercent);
      if (byPercent != 0) return byPercent;

      final byMatched = b.matchedCount.compareTo(a.matchedCount);
      if (byMatched != 0) return byMatched;

      final byMissing = a.missing.length.compareTo(b.missing.length);
      if (byMissing != 0) return byMissing;

      final priceA =
          a.recipe.estimatedPrice > 0 ? a.recipe.estimatedPrice : 9999999;
      final priceB =
          b.recipe.estimatedPrice > 0 ? b.recipe.estimatedPrice : 9999999;
      return priceA.compareTo(priceB);
    });

    return results;
  }
}