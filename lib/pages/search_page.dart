import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe_model.dart';
import '../state/recipe_provider.dart';
import '../widgets/recipe_image.dart';
import 'recipe_detail_page.dart';

class SearchPage extends StatefulWidget {
  final int searchRequestVersion;
  final String? requestedCategory;

  const SearchPage({
    super.key,
    this.searchRequestVersion = 0,
    this.requestedCategory,
  });

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  Future<List<RecipeModel>>? _searchFuture;
  String _activeCategory = 'Semua';
  String _activeQuery = '';

  @override
  void initState() {
    super.initState();
    final provider = context.read<RecipeProvider>();
    final rawCategory = widget.requestedCategory ?? provider.lastCategory;
    _activeCategory =
        provider.categories.contains(rawCategory) ? rawCategory : 'Semua';
    _activeQuery =
        widget.requestedCategory != null ? '' : provider.lastSearchQuery;
    _searchController.text = _activeQuery;
    _triggerSearch(query: _activeQuery, category: _activeCategory);
  }

  @override
  void didUpdateWidget(covariant SearchPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchRequestVersion != oldWidget.searchRequestVersion &&
        widget.requestedCategory != null) {
      _activeCategory = widget.requestedCategory!;
      _activeQuery = '';
      _searchController.clear();
      _triggerSearch(query: '', category: _activeCategory);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _triggerSearch({required String query, required String category}) {
    final provider = context.read<RecipeProvider>();
    setState(() {
      _activeQuery = query.trim();
      _activeCategory = category.trim().isEmpty ? 'Semua' : category.trim();
      _searchFuture = provider.fetchRecipes(
        query: _activeQuery,
        category: _activeCategory,
      );
    });
  }

  String _sectionTitle() {
    if (_activeQuery.isNotEmpty) {
      return 'Hasil "$_activeQuery"';
    }
    if (_activeCategory == 'Semua') {
      return 'Terbaru';
    }
    return _activeCategory;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RecipeProvider>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final palette = _SearchPalette.fromBrightness(isDark);

    return Scaffold(
      backgroundColor: palette.scaffoldBg,
      appBar: AppBar(
        backgroundColor: palette.scaffoldBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Cari Resep',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: palette.title,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              style: TextStyle(color: palette.title),
              onChanged: (_) => setState(() {}),
              onSubmitted: (value) =>
                  _triggerSearch(query: value, category: _activeCategory),
              decoration: InputDecoration(
                hintText: 'Cari menu atau bahan...',
                hintStyle: TextStyle(
                  fontSize: 14,
                  color: palette.subtitle,
                ),
                prefixIcon: Icon(Icons.search_rounded, color: palette.brand),
                filled: true,
                fillColor: palette.inputBg,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: palette.cardBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: palette.brand, width: 1.5),
                ),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_searchController.text.isNotEmpty)
                      IconButton(
                        tooltip: 'Hapus',
                        onPressed: () {
                          _searchController.clear();
                          _triggerSearch(query: '', category: _activeCategory);
                        },
                        icon: Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: palette.subtitle,
                        ),
                      ),
                    IconButton(
                      tooltip: 'Cari',
                      onPressed: () => _triggerSearch(
                        query: _searchController.text,
                        category: _activeCategory,
                      ),
                      icon: Icon(
                        Icons.arrow_forward_rounded,
                        color: palette.brand,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: provider.categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = provider.categories[index];
                final isSelected =
                    _activeQuery.isEmpty && _activeCategory == category;
                return ChoiceChip(
                  label: Text(
                    category,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? palette.brand : palette.subtitle,
                    ),
                  ),
                  selected: isSelected,
                  showCheckmark: false,
                  selectedColor: palette.chipBg,
                  backgroundColor: palette.inputBg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: isSelected ? palette.brand : palette.cardBorder,
                      width: isSelected ? 1.3 : 1,
                    ),
                  ),
                  onSelected: (_) {
                    _searchController.clear();
                    _triggerSearch(query: '', category: category);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: FutureBuilder<List<RecipeModel>>(
              future: _searchFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: palette.brand),
                        const SizedBox(height: 12),
                        Text(
                          'Memuat resep...',
                          style: TextStyle(color: palette.subtitle),
                        ),
                      ],
                    ),
                  );
                }

                if (snapshot.hasError) {
                  final cached = provider.recentCache;
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.wifi_off_rounded,
                              size: 40,
                              color: colorScheme.onErrorContainer,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              snapshot.error.toString(),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: colorScheme.onErrorContainer,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 12),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: palette.brand,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () => _triggerSearch(
                                query: _activeQuery,
                                category: _activeCategory,
                              ),
                              icon: const Icon(Icons.refresh),
                              label: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      ),
                      if (cached.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        _SectionHeader(
                          title: 'Cache Offline',
                          count: cached.length,
                          palette: palette,
                        ),
                        const SizedBox(height: 10),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 14,
                            childAspectRatio: 0.68,
                          ),
                          itemCount: cached.length,
                          itemBuilder: (context, index) => _RecipeGridCard(
                            recipe: cached[index],
                            palette: palette,
                          ),
                        ),
                      ],
                    ],
                  );
                }

                final recipes = snapshot.data ?? [];
                if (recipes.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: palette.chipBg,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.search_off_rounded,
                              size: 44,
                              color: palette.brand,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Resep tidak ditemukan',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: palette.title,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Coba kata kunci menu atau bahan lain seperti "telur", "tahu", "kangkung", atau "nasi".',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: palette.subtitle),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  color: palette.brand,
                  onRefresh: () async {
                    _triggerSearch(
                      query: _activeQuery,
                      category: _activeCategory,
                    );
                    await _searchFuture;
                  },
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                        sliver: SliverToBoxAdapter(
                          child: _SectionHeader(
                            title: _sectionTitle(),
                            count: recipes.length,
                            palette: palette,
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                        sliver: SliverGrid(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 14,
                            childAspectRatio: 0.68,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) => _RecipeGridCard(
                              recipe: recipes[index],
                              palette: palette,
                            ),
                            childCount: recipes.length,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final _SearchPalette palette;

  const _SectionHeader({
    required this.title,
    required this.count,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: palette.title,
                ),
          ),
        ),
        Text(
          '$count menu',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: palette.subtitle,
          ),
        ),
      ],
    );
  }
}

class _RecipeGridCard extends StatelessWidget {
  final RecipeModel recipe;
  final _SearchPalette palette;

  const _RecipeGridCard({
    required this.recipe,
    required this.palette,
  });

  IconData _categoryIcon(String category) {
    switch (category.trim().toLowerCase()) {
      case 'sayur':
        return Icons.eco_outlined;
      case 'berkuah':
        return Icons.soup_kitchen_outlined;
      case 'mi & nasi':
        return Icons.ramen_dining_outlined;
      case 'lauk hemat':
        return Icons.egg_alt_outlined;
      default:
        return Icons.restaurant_menu_outlined;
    }
  }

  /// Perkiraan waktu masak praktis untuk menu kos.
  String _estimateMinutes(RecipeModel item) {
    switch (item.id) {
      case 'kos_003': // Tumis Kangkung Terasi
      case 'kos_005': // Indomie Nyemek
      case 'kos_008': // Sayur Bening Bayam
      case 'kos_011': // Nasi Telur Kecap
      case 'kos_018': // Telur Dadar Daun Bawang
      case 'kos_020': // Tumis Kangkung
      case 'kos_023': // Nasi Goreng Bawang
        return '10 mnt';
      case 'kos_001': // Nasi Goreng Kampung
      case 'kos_002': // Telur Dadar Krispi
      case 'kos_004': // Sop Tahu Bakso
      case 'kos_013': // Tahu Crispy
      case 'kos_014': // Mi Goreng Sayur
      case 'kos_015': // Perkedel Tahu
      case 'kos_019': // Nasi Goreng Teri
      case 'kos_022': // Bihun Goreng
        return '15 mnt';
      case 'kos_007': // Tempe Orek Kecap
      case 'kos_010': // Telur Balado
      case 'kos_012': // Tumis Sosis Kentang
      case 'kos_016': // Sayur Sop Ekonomis
      case 'kos_017': // Tempe Orek Pedas
        return '20 mnt';
      case 'kos_006': // Ayam Kecap
      case 'kos_009': // Soto Ayam
      case 'kos_021': // Ayam Suwir Kecap
        return '25 mnt';
      default:
        return '20 mnt';
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RecipeProvider>();
    final isFav = provider.isFavorite(recipe.id);

    return Material(
      color: palette.cardBg,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: palette.cardBorder),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RecipeDetailPage(recipe: recipe),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.all(Radius.circular(16)),
                    child: RecipeImage(
                      path: recipe.thumbnail,
                      recipeId: recipe.id,
                      category: recipe.category,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Material(
                      color: Colors.white.withValues(alpha: 0.94),
                      shape: const CircleBorder(),
                      elevation: 2,
                      shadowColor: Colors.black26,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () async {
                          final added = await context
                              .read<RecipeProvider>()
                              .toggleFavorite(recipe);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(
                                  added
                                      ? '${recipe.name} disimpan ke Favorit.'
                                      : '${recipe.name} dihapus dari Favorit.',
                                ),
                                behavior: SnackBarBehavior.floating,
                                duration: const Duration(seconds: 2),
                              ),
                            );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(
                            isFav
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 18,
                            color: isFav
                                ? const Color(0xFFE53935)
                                : palette.inactiveHeart,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          recipe.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.25,
                            fontWeight: FontWeight.w700,
                            color: palette.title,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: palette.badgeBg,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          _categoryIcon(recipe.category),
                          size: 13,
                          color: palette.brand,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    recipe.category.isEmpty ? 'Menu Kos' : recipe.category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: palette.chipText,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      Icon(
                        Icons.restaurant_outlined,
                        size: 12.5,
                        color: palette.subtitle,
                      ),
                      const SizedBox(width: 3),
                      Flexible(
                        child: Text(
                          '${recipe.ingredients.length} bahan',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: palette.subtitle,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.schedule_outlined,
                        size: 12.5,
                        color: palette.subtitle,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        _estimateMinutes(recipe),
                        style: TextStyle(
                          fontSize: 11,
                          color: palette.subtitle,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchPalette {
  final Color scaffoldBg;
  final Color inputBg;
  final Color cardBg;
  final Color cardBorder;
  final Color brand;
  final Color title;
  final Color subtitle;
  final Color chipBg;
  final Color chipText;
  final Color badgeBg;
  final Color inactiveHeart;

  const _SearchPalette({
    required this.scaffoldBg,
    required this.inputBg,
    required this.cardBg,
    required this.cardBorder,
    required this.brand,
    required this.title,
    required this.subtitle,
    required this.chipBg,
    required this.chipText,
    required this.badgeBg,
    required this.inactiveHeart,
  });

  factory _SearchPalette.fromBrightness(bool isDark) {
    if (isDark) {
      return const _SearchPalette(
        scaffoldBg: Color(0xFF1A1412),
        inputBg: Color(0xFF261E1A),
        cardBg: Color(0xFF2B201A),
        cardBorder: Color(0xFF3E3028),
        brand: Color(0xFFC97848),
        title: Color(0xFFFFF1E6),
        subtitle: Color(0xFFD2BBAF),
        chipBg: Color(0xFF422E23),
        chipText: Color(0xFFF6B589),
        badgeBg: Color(0xFF422E23),
        inactiveHeart: Color(0xFF6B4F42),
      );
    }
    return const _SearchPalette(
      scaffoldBg: Color(0xFFFFF9F4),
      inputBg: Colors.white,
      cardBg: Color(0xFFFDF0E6),
      cardBorder: Color(0xFFEEDCD0),
      brand: Color(0xFF8D4B28),
      title: Color(0xFF3E271E),
      subtitle: Color(0xFF7B5C4E),
      chipBg: Color(0xFFFDE5D4),
      chipText: Color(0xFFA45328),
      badgeBg: Color(0xFFF8D8C1),
      inactiveHeart: Color(0xFF6B4F42),
    );
  }
}