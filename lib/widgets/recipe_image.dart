import 'package:cached_network_image/cached_network_image.dart';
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
      imageWidget = CachedNetworkImage(
        imageUrl: cleanPath,
        width: width,
        height: height,
        fit: fit,
        fadeInDuration: const Duration(milliseconds: 200),
        fadeOutDuration: const Duration(milliseconds: 120),
        placeholder: (context, url) => _loadingPlaceholder(context),
        errorWidget: (context, url, error) => _fallbackPlaceholder(
          context,
          isOfflineNetwork: true,
        ),
      );
    } else if (cleanPath.isNotEmpty) {
      imageWidget = Image.asset(
        cleanPath,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _fallbackPlaceholder(
          context,
          isOfflineNetwork: false,
        ),
      );
    } else {
      imageWidget = _fallbackPlaceholder(context, isOfflineNetwork: false);
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: imageWidget,
      );
    }
    return imageWidget;
  }

  Widget _loadingPlaceholder(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF332620) : const Color(0xFFF6E7DC);
    final iconColor = isDark
        ? const Color(0xFFC97848).withValues(alpha: 0.45)
        : const Color(0xFF8D4B28).withValues(alpha: 0.35);

    return Container(
      width: width,
      height: height,
      color: bg,
      alignment: Alignment.center,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final safeH = constraints.hasBoundedHeight
              ? constraints.maxHeight
              : (height != null && height!.isFinite ? height! : 120.0);
          final iconSize = (safeH * 0.24).clamp(18.0, 36.0);
          return Icon(
            Icons.restaurant_menu_rounded,
            size: iconSize,
            color: iconColor,
          );
        },
      ),
    );
  }

  Widget _fallbackPlaceholder(
    BuildContext context, {
    required bool isOfflineNetwork,
  }) {
    final isLocalKos = (recipeId ?? '').startsWith('kos_');
    if (isOfflineNetwork && !isLocalKos) {
      return _offlineNetworkPlaceholder(context);
    }
    return _styledFoodPlaceholder();
  }

  Widget _offlineNetworkPlaceholder(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgTop = isDark ? const Color(0xFF352822) : const Color(0xFFFAEADF);
    final bgBottom = isDark ? const Color(0xFF281E19) : const Color(0xFFF2D9C7);
    final badgeBg = isDark ? const Color(0xFF4B352A) : Colors.white;
    final accent = isDark ? const Color(0xFFE8A073) : const Color(0xFF8D4B28);
    final textColor = isDark
        ? const Color(0xFFD2BBAF)
        : const Color(0xFF7B5C4E);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [bgTop, bgBottom],
        ),
      ),
      alignment: Alignment.center,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final safeH = constraints.hasBoundedHeight
              ? constraints.maxHeight
              : (height != null && height!.isFinite ? height! : 120.0);
          final iconSize = (safeH * 0.2).clamp(18.0, 30.0);
          final badgePad = (iconSize * 0.45).clamp(8.0, 14.0);
          final showLabel = safeH >= 96;

          return Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(badgePad),
                  decoration: BoxDecoration(
                    color: badgeBg.withValues(alpha: isDark ? 0.9 : 0.86),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: accent.withValues(alpha: 0.16),
                    ),
                  ),
                  child: Icon(
                    Icons.restaurant_menu_rounded,
                    size: iconSize,
                    color: accent,
                  ),
                ),
                if (showLabel) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Foto offline',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: safeH >= 180 ? 12.5 : 10.5,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _styledFoodPlaceholder() {
    final style = _resolveStyle(recipeId, category);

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
      child: LayoutBuilder(
        builder: (context, constraints) {
          final safeH = constraints.hasBoundedHeight
              ? constraints.maxHeight
              : (height != null && height!.isFinite ? height! : 120.0);
          final emojiSize = (safeH * 0.34).clamp(24.0, 56.0);
          return Text(
            style.emoji,
            style: TextStyle(fontSize: emojiSize),
          );
        },
      ),
    );
  }

  _FoodVisualStyle _resolveStyle(String? id, String? cat) {
    switch (id) {
      case 'kos_001':
        return const _FoodVisualStyle(
          emoji: '🍳',
          colors: [Color(0xFFD97706), Color(0xFF92400E)],
        );
      case 'kos_002':
        return const _FoodVisualStyle(
          emoji: '🥚',
          colors: [Color(0xFFF59E0B), Color(0xFFB45309)],
        );
      case 'kos_003':
        return const _FoodVisualStyle(
          emoji: '🥬',
          colors: [Color(0xFF16A34A), Color(0xFF14532D)],
        );
      case 'kos_004':
        return const _FoodVisualStyle(
          emoji: '🍲',
          colors: [Color(0xFF0EA5E9), Color(0xFF0369A1)],
        );
      case 'kos_005':
        return const _FoodVisualStyle(
          emoji: '🍜',
          colors: [Color(0xFFEA580C), Color(0xFF9A3412)],
        );
      case 'kos_006':
        return const _FoodVisualStyle(
          emoji: '🍗',
          colors: [Color(0xFF7C2D12), Color(0xFF431407)],
        );
      case 'kos_007':
        return const _FoodVisualStyle(
          emoji: '🥘',
          colors: [Color(0xFFB45309), Color(0xFF451A03)],
        );
      case 'kos_008':
        return const _FoodVisualStyle(
          emoji: '🥗',
          colors: [Color(0xFF22C55E), Color(0xFF15803D)],
        );
      case 'kos_009':
        return const _FoodVisualStyle(
          emoji: '🥣',
          colors: [Color(0xFFEAB308), Color(0xFFA16207)],
        );
      case 'kos_010':
        return const _FoodVisualStyle(
          emoji: '🌶️',
          colors: [Color(0xFFDC2626), Color(0xFF7F1D1D)],
        );
      case 'kos_011':
        return const _FoodVisualStyle(
          emoji: '🍳',
          colors: [Color(0xFFB45309), Color(0xFF451A03)],
        );
      case 'kos_012':
        return const _FoodVisualStyle(
          emoji: '🥔',
          colors: [Color(0xFFD97706), Color(0xFF9A3412)],
        );
      case 'kos_013':
        return const _FoodVisualStyle(
          emoji: '🧊',
          colors: [Color(0xFFF59E0B), Color(0xFF7C2D12)],
        );
      case 'kos_014':
        return const _FoodVisualStyle(
          emoji: '🍜',
          colors: [Color(0xFFEA580C), Color(0xFF15803D)],
        );
      case 'kos_015':
        return const _FoodVisualStyle(
          emoji: '🥟',
          colors: [Color(0xFFEAB308), Color(0xFF92400E)],
        );
      case 'kos_016':
        return const _FoodVisualStyle(
          emoji: '🥣',
          colors: [Color(0xFF10B981), Color(0xFF047857)],
        );
      case 'kos_017':
        return const _FoodVisualStyle(
          emoji: '🌶️',
          colors: [Color(0xFFDC2626), Color(0xFF7C2D12)],
        );
      case 'kos_018':
        return const _FoodVisualStyle(
          emoji: '🥚',
          colors: [Color(0xFFFACC15), Color(0xFFB45309)],
        );
      case 'kos_019':
        return const _FoodVisualStyle(
          emoji: '🐟',
          colors: [Color(0xFF92400E), Color(0xFF1E3A8A)],
        );
      case 'kos_020':
        return const _FoodVisualStyle(
          emoji: '🥬',
          colors: [Color(0xFF22C55E), Color(0xFF166534)],
        );
      case 'kos_021':
        return const _FoodVisualStyle(
          emoji: '🍗',
          colors: [Color(0xFF9A3412), Color(0xFF431407)],
        );
      case 'kos_022':
        return const _FoodVisualStyle(
          emoji: '🍝',
          colors: [Color(0xFFF59E0B), Color(0xFF78350F)],
        );
      case 'kos_023':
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