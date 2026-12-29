import 'package:flutter/material.dart';

import '../models/recipe_model.dart';

class DapurKosPalette {
  final Color scaffoldBg;
  final Color inputBg;
  final Color cardBg;
  final Color cardBorder;
  final Color bannerBorder;
  final Color tipsBg;
  final Color brand;
  final Color title;
  final Color subtitle;
  final Color chipBg;
  final Color chipText;
  final Color badgeBg;
  final Color accentWarm;
  final Color accentAmber;
  final Color inactiveHeart;
  final Color priceBg;
  final Color priceText;
  final Color syncedBg;
  final Color syncedText;
  final Color pendingBg;
  final Color pendingText;
  final Color errorText;

  const DapurKosPalette({
    required this.scaffoldBg,
    required this.inputBg,
    required this.cardBg,
    required this.cardBorder,
    required this.bannerBorder,
    required this.tipsBg,
    required this.brand,
    required this.title,
    required this.subtitle,
    required this.chipBg,
    required this.chipText,
    required this.badgeBg,
    required this.accentWarm,
    required this.accentAmber,
    required this.inactiveHeart,
    required this.priceBg,
    required this.priceText,
    required this.syncedBg,
    required this.syncedText,
    required this.pendingBg,
    required this.pendingText,
    required this.errorText,
  });

  factory DapurKosPalette.fromBrightness(bool isDark) {
    if (isDark) {
      return const DapurKosPalette(
        scaffoldBg: Color(0xFF1A1412),
        inputBg: Color(0xFF261E1A),
        cardBg: Color(0xFF261E1A),
        cardBorder: Color(0xFF3E3028),
        bannerBorder: Color(0xFF5A3F30),
        tipsBg: Color(0xFF31241D),
        brand: Color(0xFFD2814F),
        title: Color(0xFFFFF2E8),
        subtitle: Color(0xFFD7C1B4),
        chipBg: Color(0xFF422E23),
        chipText: Color(0xFFF6B589),
        badgeBg: Color(0xFF422E23),
        accentWarm: Color(0xFFEC8A4B),
        accentAmber: Color(0xFFF4B64B),
        inactiveHeart: Color(0xFF7B5E50),
        priceBg: Color(0xFF1D3A2A),
        priceText: Color(0xFF8BE2AA),
        syncedBg: Color(0xFF1D3A2A),
        syncedText: Color(0xFF8BE2AA),
        pendingBg: Color(0xFF442E16),
        pendingText: Color(0xFFFFC16E),
        errorText: Color(0xFFFF8A80),
      );
    }
    return const DapurKosPalette(
      scaffoldBg: Color(0xFFFFF9F4),
      inputBg: Colors.white,
      cardBg: Colors.white,
      cardBorder: Color(0xFFEEDCD0),
      bannerBorder: Color(0xFFF0CEB5),
      tipsBg: Color(0xFFFDEADA),
      brand: Color(0xFF8D4B28),
      title: Color(0xFF3E271E),
      subtitle: Color(0xFF7B5C4E),
      chipBg: Color(0xFFFDE5D4),
      chipText: Color(0xFFA45328),
      badgeBg: Color(0xFFF8D8C1),
      accentWarm: Color(0xFFD96B27),
      accentAmber: Color(0xFFDC852B),
      inactiveHeart: Color(0xFF6B4F42),
      priceBg: Color(0xFFE4F4EA),
      priceText: Color(0xFF1F7A46),
      syncedBg: Color(0xFFE4F4EA),
      syncedText: Color(0xFF1F7A46),
      pendingBg: Color(0xFFFFF0D9),
      pendingText: Color(0xFFB36300),
      errorText: Color(0xFFC62828),
    );
  }
}

class RecipeMetaHelper {
  const RecipeMetaHelper._();

  static ({String duration, String shortDuration, String portion}) metaById(
    String recipeId,
  ) {
    switch (recipeId) {
      case 'kos_001': // Nasi Goreng Kampung Anak Kos
        return (
          duration: '15 menit',
          shortDuration: '15 mnt',
          portion: '1 porsi',
        );
      case 'kos_002': // Telur Dadar Krispi Warteg
        return (
          duration: '15 menit',
          shortDuration: '15 mnt',
          portion: '1 porsi',
        );
      case 'kos_003': // Tumis Kangkung Terasi Simpel
        return (
          duration: '10 menit',
          shortDuration: '10 mnt',
          portion: '2 porsi',
        );
      case 'kos_004': // Sop Tahu Bakso Bening
        return (
          duration: '15 menit',
          shortDuration: '15 mnt',
          portion: '2 porsi',
        );
      case 'kos_005': // Indomie Nyemek Kuah Kental
        return (
          duration: '10 menit',
          shortDuration: '10 mnt',
          portion: '1 porsi',
        );
      case 'kos_006': // Ayam Kecap Anak Kos
        return (
          duration: '25 menit',
          shortDuration: '25 mnt',
          portion: '2 porsi',
        );
      case 'kos_007': // Tempe Orek Kecap Pedas (diseragamkan)
        return (
          duration: '15 menit',
          shortDuration: '15 mnt',
          portion: '2 porsi',
        );
      case 'kos_008': // Sayur Bening Bayam Jagung
        return (
          duration: '10 menit',
          shortDuration: '10 mnt',
          portion: '2 porsi',
        );
      case 'kos_009': // Soto Ayam Simpel Magic Com
        return (
          duration: '25 menit',
          shortDuration: '25 mnt',
          portion: '2 porsi',
        );
      case 'kos_010': // Telur Balado Praktis
        return (
          duration: '20 menit',
          shortDuration: '20 mnt',
          portion: '2 porsi',
        );
      case 'kos_011': // Nasi Telur Kecap
        return (
          duration: '10 menit',
          shortDuration: '10 mnt',
          portion: '1 porsi',
        );
      case 'kos_012': // Tumis Sosis Kentang
        return (
          duration: '20 menit',
          shortDuration: '20 mnt',
          portion: '2 porsi',
        );
      case 'kos_013': // Tahu Crispy Sambal Kecap
        return (
          duration: '15 menit',
          shortDuration: '15 mnt',
          portion: '2 porsi',
        );
      case 'kos_014': // Mi Goreng Sayur
        return (
          duration: '15 menit',
          shortDuration: '15 mnt',
          portion: '1 porsi',
        );
      case 'kos_015': // Perkedel Tahu
        return (
          duration: '15 menit',
          shortDuration: '15 mnt',
          portion: '2 porsi',
        );
      case 'kos_016': // Sayur Sop Ekonomis
        return (
          duration: '20 menit',
          shortDuration: '20 mnt',
          portion: '2 porsi',
        );
      case 'kos_017': // Tempe Orek Pedas
        return (
          duration: '20 menit',
          shortDuration: '20 mnt',
          portion: '2 porsi',
        );
      case 'kos_018': // Telur Dadar Daun Bawang
        return (
          duration: '10 menit',
          shortDuration: '10 mnt',
          portion: '1 porsi',
        );
      case 'kos_019': // Nasi Goreng Teri
        return (
          duration: '15 menit',
          shortDuration: '15 mnt',
          portion: '1 porsi',
        );
      case 'kos_020': // Tumis Kangkung
        return (
          duration: '10 menit',
          shortDuration: '10 mnt',
          portion: '2 porsi',
        );
      case 'kos_021': // Ayam Suwir Kecap
        return (
          duration: '25 menit',
          shortDuration: '25 mnt',
          portion: '2 porsi',
        );
      case 'kos_022': // Bihun Goreng
        return (
          duration: '15 menit',
          shortDuration: '15 mnt',
          portion: '2 porsi',
        );
      case 'kos_023': // Nasi Goreng Bawang
        return (
          duration: '10 menit',
          shortDuration: '10 mnt',
          portion: '1 porsi',
        );
      default:
        return (
          duration: '15 menit',
          shortDuration: '15 mnt',
          portion: '1 porsi',
        );
    }
  }

  static IconData iconForCategory(String category) {
    switch (category.trim().toLowerCase()) {
      case 'semua':
        return Icons.rice_bowl_outlined;
      case 'lauk hemat':
      case 'breakfast':
        return Icons.egg_alt_outlined;
      case 'sayur':
      case 'vegetarian':
        return Icons.eco_outlined;
      case 'berkuah':
        return Icons.soup_kitchen_outlined;
      case 'mi & nasi':
      case 'pasta':
        return Icons.ramen_dining_outlined;
      case 'chicken':
        return Icons.restaurant_outlined;
      case 'beef':
        return Icons.lunch_dining_outlined;
      case 'seafood':
        return Icons.set_meal_outlined;
      case 'dessert':
        return Icons.cake_outlined;
      default:
        return Icons.restaurant_menu_outlined;
    }
  }
}

class IngredientMatchResult {
  final RecipeModel recipe;
  final int matchCount;
  final List<String> matchedLabels;

  const IngredientMatchResult({
    required this.recipe,
    required this.matchCount,
    required this.matchedLabels,
  });
}

/// Helper pencocokan bahan kos berbasis alias.
/// Dipakai langsung di Home & Search agar rekomendasi tetap jalan offline-first
/// dan aman tanpa bergantung pada nama method eksternal.
class IngredientSuggestionHelper {
  const IngredientSuggestionHelper._();

  static const List<({String label, IconData icon})> quickChips = [
    (label: 'Nasi', icon: Icons.rice_bowl_outlined),
    (label: 'Telur', icon: Icons.egg_alt_outlined),
    (label: 'Indomie', icon: Icons.ramen_dining_outlined),
    (label: 'Tempe', icon: Icons.lunch_dining_outlined),
    (label: 'Tahu', icon: Icons.grid_view_rounded),
    (label: 'Ayam', icon: Icons.kebab_dining_outlined),
    (label: 'Kangkung', icon: Icons.eco_outlined),
    (label: 'Sosis', icon: Icons.fastfood_outlined),
    (label: 'Kentang', icon: Icons.circle_outlined),
    (label: 'Bawang', icon: Icons.spa_outlined),
  ];

  static const Map<String, List<String>> _aliases = {
    'nasi': ['nasi', 'beras', 'rice'],
    'telur': ['telur', 'telor', 'egg'],
    'indomie': [
      'indomie',
      'mi',
      'mie',
      'mi goreng',
      'mi kuah',
      'mi instan',
      'mie instan',
      'bihun',
      'noodle',
    ],
    'tempe': ['tempe', 'tempeh'],
    'tahu': ['tahu', 'tofu'],
    'ayam': ['ayam', 'chicken'],
    'kangkung': ['kangkung'],
    'sosis': ['sosis', 'bakso', 'sausage'],
    'kentang': ['kentang', 'potato'],
    'bawang': [
      'bawang',
      'bawang merah',
      'bawang putih',
      'daun bawang',
      'onion',
    ],
  };

  static bool isQuickChip(String query) {
    final normalized = query.trim().toLowerCase();
    return quickChips.any((chip) => chip.label.toLowerCase() == normalized);
  }

  static String? canonicalLabel(String raw) {
    final normalized = raw.trim().toLowerCase();
    for (final chip in quickChips) {
      if (chip.label.toLowerCase() == normalized) {
        return chip.label;
      }
    }
    return null;
  }

  static bool _containsAlias(String text, String alias) {
    if (alias.length <= 3) {
      final pattern = RegExp(r'\b' + RegExp.escape(alias) + r'\b');
      return pattern.hasMatch(text);
    }
    return text.contains(alias);
  }

  static List<String> expandQueryTerms(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return const [];
    final terms = <String>{normalized};
    for (final entry in _aliases.entries) {
      if (entry.key == normalized || entry.value.contains(normalized)) {
        terms.addAll(entry.value);
      }
    }
    return terms.toList();
  }

  static bool matchesTextQuery(RecipeModel recipe, String query) {
    final terms = expandQueryTerms(query);
    if (terms.isEmpty) return true;
    final haystack =
        '${recipe.name} ${recipe.category} ${recipe.ingredients.join(' ')}'
            .toLowerCase();
    return terms.any((term) => _containsAlias(haystack, term));
  }

  static IngredientMatchResult evaluateRecipe(
    RecipeModel recipe,
    Iterable<String> selectedIngredients,
  ) {
    final haystack = '${recipe.name} ${recipe.ingredients.join(' ')}'
        .toLowerCase();
    final matched = <String>[];

    for (final raw in selectedIngredients) {
      final key = raw.trim().toLowerCase();
      if (key.isEmpty) continue;
      final aliases = _aliases[key] ?? [key];
      if (aliases.any((alias) => _containsAlias(haystack, alias))) {
        matched.add(raw);
      }
    }

    return IngredientMatchResult(
      recipe: recipe,
      matchCount: matched.length,
      matchedLabels: matched,
    );
  }

  static List<IngredientMatchResult> filterAndRank(
    List<RecipeModel> recipes,
    Iterable<String> selectedIngredients,
  ) {
    if (selectedIngredients.isEmpty) {
      return recipes
          .map(
            (r) => IngredientMatchResult(
              recipe: r,
              matchCount: 0,
              matchedLabels: const [],
            ),
          )
          .toList();
    }

    final ranked = recipes
        .map((r) => evaluateRecipe(r, selectedIngredients))
        .where((item) => item.matchCount > 0)
        .toList();

    ranked.sort((a, b) {
      final byMatch = b.matchCount.compareTo(a.matchCount);
      if (byMatch != 0) return byMatch;

      final priceA = a.recipe.estimatedPrice > 0
          ? a.recipe.estimatedPrice
          : 999999;
      final priceB = b.recipe.estimatedPrice > 0
          ? b.recipe.estimatedPrice
          : 999999;
      final byPrice = priceA.compareTo(priceB);
      if (byPrice != 0) return byPrice;

      return a.recipe.name.compareTo(b.recipe.name);
    });

    return ranked;
  }
}
