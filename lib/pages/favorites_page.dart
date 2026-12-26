import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/recipe_provider.dart';
import '../widgets/recipe_image.dart';
import 'recipe_detail_page.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RecipeProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final allFavorites = provider.favorites;
    final favorites = allFavorites
        .where((f) => f.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resep Favorit'),
        actions: [
          if (provider.isSyncing)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else
            IconButton(
              tooltip: 'Sinkronkan ke Cloud',
              onPressed: provider.syncWithCloud,
              icon: const Icon(Icons.sync_rounded),
            ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  provider.pendingCount > 0
                      ? Icons.cloud_upload_outlined
                      : Icons.cloud_done_outlined,
                  size: 18,
                  color: provider.pendingCount > 0
                      ? colorScheme.primary
                      : Colors.green,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    provider.pendingCount > 0
                        ? '${provider.pendingCount} favorit akan dicadangkan saat online'
                        : 'Favoritmu sudah dicadangkan',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          if (allFavorites.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                onChanged: (value) => setState(() => _query = value.trim()),
                decoration: const InputDecoration(
                  hintText: 'Cari di favorit...',
                  prefixIcon: Icon(Icons.search),
                  isDense: true,
                ),
              ),
            ),
          Expanded(
            child: favorites.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.favorite_border_rounded,
                            size: 56,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            allFavorites.isEmpty
                                ? 'Belum ada resep favorit'
                                : 'Tidak ada yang cocok',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Buka salah satu resep lalu tekan ikon hati untuk menyimpannya agar tetap bisa dibaca saat offline.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: favorites.length,
                    itemBuilder: (context, index) {
                      final fav = favorites[index];
                      final isSynced = fav.syncStatus == 'synced';
                      final notes = provider.notesForRecipe(fav.id);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(10),
                          leading: RecipeImage(
                            path: fav.thumbnail,
                            recipeId: fav.id,
                            category: fav.category,
                            width: 60,
                            height: 60,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          title: Text(
                            fav.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            [
                              notes.isEmpty
                                  ? (fav.category.isEmpty
                                      ? 'Favorit'
                                      : fav.category)
                                  : 'Catatanmu: ${notes.first.noteText}',
                              if (!isSynced) 'Belum dicadangkan',
                            ].join('\n'),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: IconButton(
                            tooltip: 'Hapus Favorit',
                            icon: Icon(
                              Icons.delete_outline,
                              color: colorScheme.error,
                            ),
                            onPressed: () {
                              final recipe = fav.toRecipeModel();
                              provider.toggleFavorite(recipe);
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text('${fav.name} dihapus.'),
                                    persist: false,
                                    action: SnackBarAction(
                                      label: 'Urungkan',
                                      onPressed: () {
                                        if (!provider.isFavorite(recipe.id)) {
                                          provider.toggleFavorite(recipe);
                                        }
                                      },
                                    ),
                                  ),
                                );
                            },
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => RecipeDetailPage(
                                  recipe: fav.toRecipeModel(),
                                ),
                              ),
                            );
                          },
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