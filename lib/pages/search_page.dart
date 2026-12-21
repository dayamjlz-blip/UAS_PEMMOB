import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe_model.dart';
import '../state/recipe_provider.dart';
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
  String _activeCategory = 'Chicken';
  String _activeQuery = '';

  @override
  void initState() {
    super.initState();
    final provider = context.read<RecipeProvider>();
    _activeCategory = widget.requestedCategory ?? provider.lastCategory;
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
      _activeCategory = category.trim();
      _searchFuture = provider.fetchRecipes(
        query: _activeQuery,
        category: _activeCategory,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RecipeProvider>();
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Cari Resep')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (value) =>
                  _triggerSearch(query: value, category: _activeCategory),
              decoration: InputDecoration(
                hintText: 'Cari nama menu (mis. Chicken, Fried Rice)...',
                prefixIcon: const Icon(Icons.search),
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
                        icon: const Icon(Icons.close),
                      ),
                    IconButton(
                      tooltip: 'Cari',
                      onPressed: () => _triggerSearch(
                        query: _searchController.text,
                        category: _activeCategory,
                      ),
                      icon: const Icon(Icons.arrow_forward_rounded),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(
            height: 46,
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
                  label: Text(category),
                  selected: isSelected,
                  onSelected: (_) {
                    _searchController.clear();
                    _triggerSearch(query: '', category: category);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: FutureBuilder<List<RecipeModel>>(
              future: _searchFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 12),
                        Text('Memuat resep dari TheMealDB...'),
                      ],
                    ),
                  );
                }

                if (snapshot.hasError) {
                  final cached = provider.recentCache;
                  return ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(14),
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
                        const SizedBox(height: 20),
                        Text(
                          'Menampilkan Cache Offline (${cached.length} resep)',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 8),
                        ...cached.map((item) => _RecipeListCard(recipe: item)),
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
                          Icon(
                            Icons.search_off_rounded,
                            size: 56,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Resep tidak ditemukan',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Coba gunakan kata kunci lain dalam Bahasa Inggris (misalnya "egg", "rice", atau "chicken").',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: recipes.length,
                  itemBuilder: (context, index) {
                    return _RecipeListCard(recipe: recipes[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _RecipeListCard extends StatelessWidget {
  final RecipeModel recipe;

  const _RecipeListCard({required this.recipe});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RecipeProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final isFav = provider.isFavorite(recipe.id);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.all(10),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            recipe.thumbnail,
            width: 64,
            height: 64,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              width: 64,
              height: 64,
              color: colorScheme.surfaceContainerHighest,
              child: const Icon(Icons.restaurant_outlined),
            ),
          ),
        ),
        title: Text(
          recipe.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            recipe.category.isEmpty ? 'Resep Hemat' : recipe.category,
            style: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
        ),
        trailing: Icon(
          isFav ? Icons.favorite : Icons.chevron_right,
          color: isFav ? colorScheme.primary : colorScheme.onSurfaceVariant,
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RecipeDetailPage(recipe: recipe),
            ),
          );
        },
      ),
    );
  }
}