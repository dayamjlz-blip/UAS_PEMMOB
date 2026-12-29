import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe_model.dart';
import '../state/recipe_provider.dart';
import '../utils/dapur_kos_ui.dart';
import '../utils/price_formatter.dart';
import '../widgets/recipe_image.dart';
import 'recipe_detail_page.dart';

class SearchPage extends StatefulWidget {
  final int searchRequestVersion;
  final String? requestedCategory;
  final String? requestedQuery;

  const SearchPage({
    super.key,
    this.searchRequestVersion = 0,
    this.requestedCategory,
    this.requestedQuery,
  });

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  static const int _maxCacheItems = 30;

  final TextEditingController _searchController = TextEditingController();
  final Set<String> _selectedIngredients = {};
  Future<List<RecipeModel>>? _searchFuture;
  String _activeCategory = 'Semua';
  String _activeQuery = '';

  @override
  void initState() {
    super.initState();
    final provider = context.read<RecipeProvider>();
    final rawCategory = widget.requestedCategory ?? provider.lastCategory;
    _activeCategory = provider.categories.contains(rawCategory)
        ? rawCategory
        : 'Semua';

    final incomingQuery = widget.requestedQuery?.trim();
    if (incomingQuery != null && incomingQuery.isNotEmpty) {
      final matchedChip = IngredientSuggestionHelper.canonicalLabel(
        incomingQuery,
      );
      if (matchedChip != null) {
        _selectedIngredients.add(matchedChip);
        _activeQuery = '';
      } else {
        _activeQuery = incomingQuery;
      }
    } else {
      _activeQuery = widget.requestedCategory != null
          ? ''
          : provider.lastSearchQuery;
    }

    _searchController.text = _activeQuery;
    _triggerSearch(query: _activeQuery, category: _activeCategory);
  }

  @override
  void didUpdateWidget(covariant SearchPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchRequestVersion == oldWidget.searchRequestVersion) {
      return;
    }

    final provider = context.read<RecipeProvider>();
    final incomingQuery = widget.requestedQuery?.trim();

    if (incomingQuery != null && incomingQuery.isNotEmpty) {
      final matchedChip = IngredientSuggestionHelper.canonicalLabel(
        incomingQuery,
      );
      _activeCategory = 'Semua';
      if (matchedChip != null) {
        _selectedIngredients
          ..clear()
          ..add(matchedChip);
        _activeQuery = '';
        _searchController.clear();
      } else {
        _selectedIngredients.clear();
        _activeQuery = incomingQuery;
        _searchController.text = incomingQuery;
      }
      _triggerSearch(query: _activeQuery, category: _activeCategory);
      return;
    }

    if (widget.requestedCategory != null) {
      _selectedIngredients.clear();
      _activeCategory = provider.categories.contains(widget.requestedCategory)
          ? widget.requestedCategory!
          : 'Semua';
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

  void _toggleIngredientChip(String label) {
    final hadTextQuery = _activeQuery.isNotEmpty;
    setState(() {
      if (_selectedIngredients.contains(label)) {
        _selectedIngredients.remove(label);
      } else {
        _selectedIngredients.add(label);
      }
      if (hadTextQuery) {
        _searchController.clear();
        _activeQuery = '';
      }
    });

    if (hadTextQuery) {
      _triggerSearch(query: '', category: _activeCategory);
    }
  }

  void _submitTextQuery(String value) {
    if (_selectedIngredients.isNotEmpty) {
      setState(_selectedIngredients.clear);
    }
    _triggerSearch(query: value, category: _activeCategory);
  }

  String _sectionTitle() {
    if (_selectedIngredients.isNotEmpty) {
      return 'Rekomendasi (${_selectedIngredients.join(", ")})';
    }
    if (_activeQuery.isNotEmpty) {
      return 'Hasil "$_activeQuery"';
    }
    if (_activeCategory == 'Semua') {
      return 'Semua Menu Kos';
    }
    return _activeCategory;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RecipeProvider>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final palette = DapurKosPalette.fromBrightness(isDark);

    return Scaffold(
      backgroundColor: palette.scaffoldBg,
      appBar: AppBar(
        backgroundColor: palette.scaffoldBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Cari Resep',
          style: TextStyle(fontWeight: FontWeight.w800, color: palette.title),
        ),
        actions: [
          if (_selectedIngredients.isNotEmpty)
            TextButton(
              onPressed: () => setState(_selectedIngredients.clear),
              child: Text(
                'Reset Bahan',
                style: TextStyle(
                  color: palette.brand,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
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
              onSubmitted: _submitTextQuery,
              decoration: InputDecoration(
                hintText: 'Cari menu atau bahan (mis. telur, indomie)...',
                hintStyle: TextStyle(fontSize: 13.5, color: palette.subtitle),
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
                      onPressed: () => _submitTextQuery(_searchController.text),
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
          // Strip kategori
          SizedBox(
            height: 40,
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
                      fontSize: 12.8,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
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
          const SizedBox(height: 8),
          // Strip rekomendasi bahan yang tersedia di kos (multi-pilih)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Punya bahan apa di kos? (bisa pilih lebih dari satu)',
              style: TextStyle(
                fontSize: 11.8,
                fontWeight: FontWeight.w600,
                color: palette.subtitle,
              ),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 36,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: IngredientSuggestionHelper.quickChips.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (context, index) {
                final chip = IngredientSuggestionHelper.quickChips[index];
                final isSelected = _selectedIngredients.contains(chip.label);
                return FilterChip(
                  label: Text(
                    chip.label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected ? Colors.white : palette.title,
                    ),
                  ),
                  avatar: Icon(
                    chip.icon,
                    size: 14,
                    color: isSelected ? Colors.white : palette.brand,
                  ),
                  selected: isSelected,
                  showCheckmark: false,
                  selectedColor: palette.brand,
                  backgroundColor: palette.inputBg,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  visualDensity: VisualDensity.compact,
                  shape: StadiumBorder(
                    side: BorderSide(
                      color: isSelected ? palette.brand : palette.cardBorder,
                    ),
                  ),
                  onSelected: (_) => _toggleIngredientChip(chip.label),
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
                  return _buildOfflineFallback(
                    context: context,
                    provider: provider,
                    errorMessage: snapshot.error.toString(),
                    colorScheme: colorScheme,
                    palette: palette,
                  );
                }

                final rawRecipes = snapshot.data ?? [];
                final ranked = IngredientSuggestionHelper.filterAndRank(
                  rawRecipes,
                  _selectedIngredients,
                );

                if (ranked.isEmpty) {
                  return _buildEmptyState(theme, palette);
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
                            count: ranked.length,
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
                                childAspectRatio: 0.62,
                              ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) => _RecipeGridCard(
                              result: ranked[index],
                              totalSelectedIngredients:
                                  _selectedIngredients.length,
                              palette: palette,
                            ),
                            childCount: ranked.length,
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

  Widget _buildOfflineFallback({
    required BuildContext context,
    required RecipeProvider provider,
    required String errorMessage,
    required ColorScheme colorScheme,
    required DapurKosPalette palette,
  }) {
    final cached = provider.recentCache;
    final cleanCategory = _activeCategory.trim().toLowerCase();

    var pool = cached;
    if (cleanCategory.isNotEmpty && cleanCategory != 'semua') {
      final byCat = cached
          .where((r) => r.category.toLowerCase() == cleanCategory)
          .toList();
      if (byCat.isNotEmpty) {
        pool = byCat;
      }
    }

    List<IngredientMatchResult> filtered;
    String offlineNote;

    if (_selectedIngredients.isNotEmpty) {
      final matched = IngredientSuggestionHelper.filterAndRank(
        pool,
        _selectedIngredients,
      );
      if (matched.isNotEmpty) {
        filtered = matched;
        offlineNote =
            'Menampilkan ${matched.length} resep cocok bahan dari cache offline.';
      } else {
        filtered = IngredientSuggestionHelper.filterAndRank(cached, const []);
        offlineNote =
            'Tidak ada cache yang cocok dengan bahan dipilih. Menampilkan ${cached.length} resep lokal.';
      }
    } else if (_activeQuery.isNotEmpty) {
      final matched = pool
          .where(
            (r) => IngredientSuggestionHelper.matchesTextQuery(r, _activeQuery),
          )
          .toList();
      if (matched.isNotEmpty) {
        filtered = IngredientSuggestionHelper.filterAndRank(matched, const []);
        offlineNote =
            'Menampilkan ${matched.length} hasil cocok "$_activeQuery" dari cache offline.';
      } else {
        filtered = IngredientSuggestionHelper.filterAndRank(cached, const []);
        offlineNote =
            'Tidak ada cache untuk "$_activeQuery". Menampilkan seluruh ${cached.length} resep lokal.';
      }
    } else {
      filtered = IngredientSuggestionHelper.filterAndRank(pool, const []);
      offlineNote =
          'Menampilkan ${pool.length} resep dari cache lokal SQLite (maks. $_maxCacheItems menu).';
    }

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
                errorMessage,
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
        const SizedBox(height: 18),
        if (cached.isNotEmpty) ...[
          _SectionHeader(
            title: 'Cache Offline',
            count: filtered.length,
            countLabel: filtered.length == cached.length
                ? '${cached.length}/$_maxCacheItems menu'
                : '${filtered.length} dari ${cached.length} menu',
            palette: palette,
          ),
          const SizedBox(height: 6),
          Text(
            offlineNote,
            style: TextStyle(fontSize: 12, color: palette.subtitle),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 14,
              childAspectRatio: 0.62,
            ),
            itemCount: filtered.length,
            itemBuilder: (context, index) => _RecipeGridCard(
              result: filtered[index],
              totalSelectedIngredients: _selectedIngredients.length,
              palette: palette,
            ),
          ),
        ] else ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: palette.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: palette.cardBorder),
            ),
            child: Row(
              children: [
                Icon(Icons.inventory_2_outlined, color: palette.brand),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Belum ada cache pencarian offline. Muat daftar resep sekali agar hingga $_maxCacheItems menu tersimpan di perangkat.',
                    style: TextStyle(fontSize: 12.5, color: palette.subtitle),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildEmptyState(ThemeData theme, DapurKosPalette palette) {
    final isIngredientMode = _selectedIngredients.isNotEmpty;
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
              isIngredientMode
                  ? 'Belum ada resep cocok bahan ini'
                  : 'Resep tidak ditemukan',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: palette.title,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isIngredientMode
                  ? 'Coba kurangi pilihan bahan atau ubah kategori ke "Semua".'
                  : 'Coba kata kunci menu atau bahan seperti "telur", "nasi", "indomie", "tempe", "tahu", atau "ayam".',
              textAlign: TextAlign.center,
              style: TextStyle(color: palette.subtitle),
            ),
            if (isIngredientMode || _activeCategory != 'Semua') ...[
              const SizedBox(height: 14),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: palette.brand,
                  side: BorderSide(color: palette.brand),
                  shape: const StadiumBorder(),
                ),
                onPressed: () {
                  _searchController.clear();
                  setState(_selectedIngredients.clear);
                  _triggerSearch(query: '', category: 'Semua');
                },
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Tampilkan Semua Resep'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final String? countLabel;
  final DapurKosPalette palette;

  const _SectionHeader({
    required this.title,
    required this.count,
    this.countLabel,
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
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800, color: palette.title),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          countLabel ?? '$count menu',
          style: TextStyle(
            fontSize: 12.2,
            fontWeight: FontWeight.w600,
            color: palette.subtitle,
          ),
        ),
      ],
    );
  }
}

class _RecipeGridCard extends StatelessWidget {
  final IngredientMatchResult result;
  final int totalSelectedIngredients;
  final DapurKosPalette palette;

  const _RecipeGridCard({
    required this.result,
    required this.totalSelectedIngredients,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final recipe = result.recipe;
    final meta = RecipeMetaHelper.metaById(recipe.id);
    final isFav = context.select<RecipeProvider, bool>(
      (p) => p.isFavorite(recipe.id),
    );
    final ingredientCount = context.select<RecipeProvider, int?>(
      (p) => p.getIngredientCount(recipe),
    );
    final ingredientLabel = ingredientCount == null
        ? '... bahan'
        : '$ingredientCount bahan';
    final catLabel = recipe.category.trim().isEmpty
        ? 'Menu Kos'
        : recipe.category.trim();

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
            MaterialPageRoute(builder: (_) => RecipeDetailPage(recipe: recipe)),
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
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(17),
                    ),
                    child: RecipeImage(
                      path: recipe.thumbnail,
                      recipeId: recipe.id,
                      category: recipe.category,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  if (totalSelectedIngredients > 0 && result.matchCount > 0)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1F7A46)
                              .withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Cocok ${result.matchCount}/$totalSelectedIngredients',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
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
              padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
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
                            fontSize: 13,
                            height: 1.2,
                            fontWeight: FontWeight.w700,
                            color: palette.title,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: palette.badgeBg,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          RecipeMetaHelper.iconForCategory(catLabel),
                          size: 12,
                          color: palette.brand,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    catLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.8,
                      fontWeight: FontWeight.w700,
                      color: palette.chipText,
                    ),
                  ),
                  if (recipe.estimatedPrice > 0) ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: palette.priceBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        PriceFormatter.formatRupiah(recipe.estimatedPrice),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.8,
                          fontWeight: FontWeight.w700,
                          color: palette.priceText,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.restaurant_outlined,
                        size: 12,
                        color: palette.subtitle,
                      ),
                      const SizedBox(width: 3),
                      Flexible(
                        child: Text(
                          ingredientLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.8,
                            color: palette.subtitle,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Icon(
                        Icons.schedule_outlined,
                        size: 12,
                        color: palette.subtitle,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        meta.shortDuration,
                        style: TextStyle(
                          fontSize: 10.8,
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
