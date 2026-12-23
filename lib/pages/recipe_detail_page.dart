import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe_model.dart';
import '../state/recipe_provider.dart';
import '../widgets/recipe_image.dart';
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
  final Set<int> _checkedIngredients = {};
  final Set<int> _checkedSteps = {};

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

  List<String> get _steps => _recipe.instructions
      .split(RegExp(r'[\r\n]+'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  void _openNotes() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RecipeNotePage(
          recipeId: _recipe.id,
          recipeName: _recipe.name,
        ),
      ),
    );
  }

  Future<void> _quickNote(String prefix) async {
    var text = '$prefix: ';
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(prefix),
        content: TextFormField(
          initialValue: text,
          autofocus: true,
          maxLines: 3,
          onChanged: (value) => text = value,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, text),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (result == null || !mounted) return;
    if (result.trim().isEmpty || result.trim() == '$prefix:') return;
    await context.read<RecipeProvider>().saveNote(
          recipeId: _recipe.id,
          recipeName: _recipe.name,
          noteText: result,
        );
  }

  Widget _checklist(String title, List<String> items, Set<int> checked) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                '$title (${checked.length}/${items.length})',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text('Belum tersedia.'),
              ),
            for (var i = 0; i < items.length; i++)
              CheckboxListTile(
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
                value: checked.contains(i),
                title: Text(
                  items[i],
                  style: TextStyle(
                    decoration: checked.contains(i)
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                onChanged: (value) => setState(() {
                  value == true ? checked.add(i) : checked.remove(i);
                }),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RecipeProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final isFav = provider.isFavorite(_recipe.id);
    final notes = provider.notesForRecipe(_recipe.id);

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
          RecipeImage(
            path: _recipe.thumbnail,
            recipeId: _recipe.id,
            category: _recipe.category,
            width: double.infinity,
            height: 260,
            fit: BoxFit.cover,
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
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Catatanku',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        for (final note in notes.take(3))
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text('• ${note.noteText}'),
                          ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final label in const [
                              'Ganti bahan',
                              'Porsi',
                              'Rasa',
                            ])
                              ActionChip(
                                avatar: const Icon(Icons.add, size: 16),
                                label: Text(label),
                                onPressed: () => _quickNote(label),
                              ),
                          ],
                        ),
                        if (notes.isNotEmpty)
                          TextButton(
                            onPressed: _openNotes,
                            child: Text('Kelola catatan (${notes.length})'),
                          ),
                      ],
                    ),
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
                  _checklist(
                    'Daftar Bahan',
                    _recipe.ingredients,
                    _checkedIngredients,
                  ),
                  const SizedBox(height: 12),
                  _checklist('Langkah Memasak', _steps, _checkedSteps),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}