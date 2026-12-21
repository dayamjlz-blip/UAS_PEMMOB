import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe_model.dart';
import '../state/recipe_provider.dart';
import 'recipe_note_page.dart';

class RecipeDetailPage extends StatefulWidget {
  final RecipeModel recipe;

  const RecipeDetailPage({super.key, required this.recipe});

  @override
  State<RecipeDetailPage> createState() => _RecipeDetailPageState();
}

class _RecipeDetailPageState extends State<RecipeDetailPage> {
  late RecipeModel _recipe;
  bool _isLoadingDetail = false;
  String? _detailError;

  @override
  void initState() {
    super.initState();
    _recipe = widget.recipe;
    if (!_recipe.hasFullDetails) {
      _loadFullDetails();
    }
  }

  Future<void> _loadFullDetails() async {
    setState(() {
      _isLoadingDetail = true;
      _detailError = null;
    });

    try {
      final full =
          await context.read<RecipeProvider>().getRecipeDetail(_recipe);
      if (!mounted) return;
      setState(() {
        _recipe = full;
        _isLoadingDetail = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _detailError = e.toString();
        _isLoadingDetail = false;
      });
    }
  }

  Future<void> _toggleFavorite() async {
    final added = await context.read<RecipeProvider>().toggleFavorite(_recipe);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added
              ? 'Resep disimpan ke Favorit (offline-ready).'
              : 'Resep dihapus dari Favorit.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RecipeProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final isFav = provider.isFavorite(_recipe.id);
    final noteCount = provider.notesForRecipe(_recipe.id).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Resep'),
        actions: [
          IconButton(
            tooltip: isFav ? 'Hapus Favorit' : 'Simpan Favorit',
            onPressed: _toggleFavorite,
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_outline,
              color: isFav ? colorScheme.primary : null,
            ),
          ),
        ],
      ),
      body: ListView(
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: Image.network(
              _recipe.thumbnail,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                color: colorScheme.surfaceContainerHighest,
                child: const Icon(Icons.restaurant_menu, size: 64),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _recipe.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (_recipe.category.isNotEmpty)
                      Chip(
                        avatar: const Icon(Icons.category_outlined, size: 16),
                        label: Text(_recipe.category),
                      ),
                    if (_recipe.area.isNotEmpty)
                      Chip(
                        avatar: const Icon(Icons.public, size: 16),
                        label: Text(_recipe.area),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RecipeNotePage(
                          recipeId: _recipe.id,
                          recipeName: _recipe.name,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit_note_rounded),
                  label: Text(
                    noteCount > 0
                        ? 'Catatan Modifikasi Pribadi ($noteCount)'
                        : 'Tulis Catatan Modifikasi Pribadi',
                  ),
                ),
                const SizedBox(height: 16),
                if (_isLoadingDetail)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_detailError != null && !_recipe.hasFullDetails)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Detail bahan & langkah belum bisa dimuat ($_detailError). Simpan ke Favorit saat online agar bisa dibuka penuh tanpa internet.',
                          style: TextStyle(color: colorScheme.onErrorContainer),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: _loadFullDetails,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Muat Ulang Detail'),
                        ),
                      ],
                    ),
                  )
                else ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Daftar Bahan',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 10),
                          if (_recipe.ingredients.isEmpty)
                            const Text('Daftar bahan belum tersedia.')
                          else
                            ..._recipe.ingredients.map(
                              (item) => Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.check_circle_outline,
                                      size: 18,
                                      color: colorScheme.primary,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(child: Text(item)),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Langkah Memasak',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _recipe.instructions.isEmpty
                                ? 'Langkah memasak belum tersedia.'
                                : _recipe.instructions,
                            style: const TextStyle(height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}