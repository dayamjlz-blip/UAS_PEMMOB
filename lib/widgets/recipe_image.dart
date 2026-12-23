import 'package:flutter/material.dart';

class RecipeImage extends StatelessWidget {
  final String path;
  final String? recipeId;
  final String? category;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const RecipeImage({
    super.key,
    required this.path,
    this.recipeId,
    this.category,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final cleanPath = path.trim();
    Widget imageWidget;

    if (cleanPath.startsWith('http')) {
      imageWidget = Image.network(
        cleanPath,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _styledFoodPlaceholder(),
      );
    } else if (cleanPath.isNotEmpty) {
      imageWidget = Image.asset(
        cleanPath,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _styledFoodPlaceholder(),
      );
    } else {
      imageWidget = _styledFoodPlaceholder();
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: imageWidget,
      );
    }
    return imageWidget;
  }

  Widget _styledFoodPlaceholder() {
    final style = _resolveStyle(recipeId, category);
    final isLarge = (height ?? 0) >= 150;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: style.colors,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        style.emoji,
        style: TextStyle(fontSize: isLarge ? 72 : 28),
      ),
    );
  }

  _FoodVisualStyle _resolveStyle(String? id, String? cat) {
    switch (id) {
      case 'kos_001': // Nasi Goreng Kampung Anak Kos
        return const _FoodVisualStyle(
          emoji: '🍳',
          colors: [Color(0xFFD97706), Color(0xFF92400E)],
        );
      case 'kos_002': // Telur Dadar Krispi Warteg
        return const _FoodVisualStyle(
          emoji: '🥚',
          colors: [Color(0xFFF59E0B), Color(0xFFB45309)],
        );
      case 'kos_003': // Tumis Kangkung Terasi Simpel
        return const _FoodVisualStyle(
          emoji: '🥬',
          colors: [Color(0xFF16A34A), Color(0xFF14532D)],
        );
      case 'kos_004': // Sop Tahu Bakso Bening
        return const _FoodVisualStyle(
          emoji: '🍲',
          colors: [Color(0xFF0EA5E9), Color(0xFF0369A1)],
        );
      case 'kos_005': // Indomie Nyemek Kuah Kental
        return const _FoodVisualStyle(
          emoji: '🍜',
          colors: [Color(0xFFEA580C), Color(0xFF9A3412)],
        );
      case 'kos_006': // Ayam Kecap Anak Kos
        return const _FoodVisualStyle(
          emoji: '🍗',
          colors: [Color(0xFF7C2D12), Color(0xFF431407)],
        );
      case 'kos_007': // Tempe Orek Kecap Pedas
        return const _FoodVisualStyle(
          emoji: '🥘',
          colors: [Color(0xFFB45309), Color(0xFF451A03)],
        );
      case 'kos_008': // Sayur Bening Bayam Jagung
        return const _FoodVisualStyle(
          emoji: '🥗',
          colors: [Color(0xFF22C55E), Color(0xFF15803D)],
        );
      case 'kos_009': // Soto Ayam Simpel Magic Com
        return const _FoodVisualStyle(
          emoji: '🥣',
          colors: [Color(0xFFEAB308), Color(0xFFA16207)],
        );
      case 'kos_010': // Telur Balado Praktis
        return const _FoodVisualStyle(
          emoji: '🌶️',
          colors: [Color(0xFFDC2626), Color(0xFF7F1D1D)],
        );
      case 'kos_011': // Nasi Telur Kecap
        return const _FoodVisualStyle(
          emoji: '🍳',
          colors: [Color(0xFFB45309), Color(0xFF451A03)],
        );
      case 'kos_012': // Tumis Sosis Kentang
        return const _FoodVisualStyle(
          emoji: '🥔',
          colors: [Color(0xFFD97706), Color(0xFF9A3412)],
        );
      case 'kos_013': // Tahu Crispy Sambal Kecap
        return const _FoodVisualStyle(
          emoji: '🧊',
          colors: [Color(0xFFF59E0B), Color(0xFF7C2D12)],
        );
      case 'kos_014': // Mi Goreng Sayur
        return const _FoodVisualStyle(
          emoji: '🍜',
          colors: [Color(0xFFEA580C), Color(0xFF15803D)],
        );
      case 'kos_015': // Perkedel Tahu
        return const _FoodVisualStyle(
          emoji: '🥟',
          colors: [Color(0xFFEAB308), Color(0xFF92400E)],
        );
      case 'kos_016': // Sayur Sop Ekonomis
        return const _FoodVisualStyle(
          emoji: '🥣',
          colors: [Color(0xFF10B981), Color(0xFF047857)],
        );
      case 'kos_017': // Tempe Orek Pedas
        return const _FoodVisualStyle(
          emoji: '🌶️',
          colors: [Color(0xFFDC2626), Color(0xFF7C2D12)],
        );
      case 'kos_018': // Telur Dadar Daun Bawang
        return const _FoodVisualStyle(
          emoji: '🥚',
          colors: [Color(0xFFFACC15), Color(0xFFB45309)],
        );
      case 'kos_019': // Nasi Goreng Teri
        return const _FoodVisualStyle(
          emoji: '🐟',
          colors: [Color(0xFF92400E), Color(0xFF1E3A8A)],
        );
      case 'kos_020': // Tumis Kangkung
        return const _FoodVisualStyle(
          emoji: '🥬',
          colors: [Color(0xFF22C55E), Color(0xFF166534)],
        );
      case 'kos_021': // Ayam Suwir Kecap
        return const _FoodVisualStyle(
          emoji: '🍗',
          colors: [Color(0xFF9A3412), Color(0xFF431407)],
        );
      case 'kos_022': // Bihun Goreng
        return const _FoodVisualStyle(
          emoji: '🍝',
          colors: [Color(0xFFF59E0B), Color(0xFF78350F)],
        );
      case 'kos_023': // Nasi Goreng Bawang
        return const _FoodVisualStyle(
          emoji: '🧄',
          colors: [Color(0xFFD97706), Color(0xFF713F12)],
        );
    }

    switch ((cat ?? '').toLowerCase()) {
      case 'sayur':
        return const _FoodVisualStyle(
          emoji: '🥬',
          colors: [Color(0xFF16A34A), Color(0xFF14532D)],
        );
      case 'berkuah':
        return const _FoodVisualStyle(
          emoji: '🍲',
          colors: [Color(0xFF0EA5E9), Color(0xFF0369A1)],
        );
      case 'mi & nasi':
        return const _FoodVisualStyle(
          emoji: '🍜',
          colors: [Color(0xFFEA580C), Color(0xFF9A3412)],
        );
      default:
        return const _FoodVisualStyle(
          emoji: '🍽️',
          colors: [Color(0xFFC2410C), Color(0xFF7C2D12)],
        );
    }
  }
}

class _FoodVisualStyle {
  final String emoji;
  final List<Color> colors;

  const _FoodVisualStyle({
    required this.emoji,
    required this.colors,
  });
}