import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe_model.dart';
import '../state/recipe_provider.dart';
import '../utils/price_formatter.dart';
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
    if (!_recipe.hasCompleteDetails) {
      _loadFullDetails();
    }
  }

  Future<void> _loadFullDetails() async {
    setState(() {
      _isLoadingDetail = true;
      _detailError = null;
    });

    try {
      final full = await context.read<RecipeProvider>().getRecipeDetail(
        _recipe,
      );
      if (!mounted) return;
      setState(() {
        _recipe = full;
        _isLoadingDetail = false;
        _detailError = full.hasCompleteDetails ? null : 'Detail bahan atau langkah memasak belum tersimpan di cache offline.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _detailError = 'Detail bahan atau langkah memasak belum bisa dimuat. Periksa koneksi internet lalu coba lagi.';
        _isLoadingDetail = false;
      });
    }
  }

  Future<void> _toggleFavorite() async {
    final added = await context.read<RecipeProvider>().toggleFavorite(_recipe);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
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
        builder: (_) =>
            RecipeNotePage(recipeId: _recipe.id, recipeName: _recipe.name),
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

  Widget _metaChip({
    required IconData icon,
    required String label,
    required _DetailPalette palette,
    bool highlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: highlight ? palette.chipBg : palette.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlight
              ? palette.brand.withValues(alpha: 0.35)
              : palette.cardBorder,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 15,
            color: highlight ? palette.brand : palette.subtitle,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: highlight ? palette.brand : palette.title,
            ),
          ),
        ],
      ),
    );
  }

  Widget _checklist(
    String title,
    List<String> items,
    Set<int> checked,
    _DetailPalette palette,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: palette.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.cardBorder),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 8),
            child: Text(
              '$title (${checked.length}/${items.length})',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800, color: palette.title),
            ),
          ),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: palette.subtitle,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Belum tersimpan di perangkat. Hubungkan ke internet lalu tekan Muat Ulang Detail.',
                      style: TextStyle(fontSize: 12.5, color: palette.subtitle),
                    ),
                  ),
                ],
              ),
            ),
          for (var i = 0; i < items.length; i++)
            CheckboxListTile(
              dense: true,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: palette.brand,
              checkColor: Colors.white,
              value: checked.contains(i),
              title: Text(
                items[i],
                style: TextStyle(
                  color: checked.contains(i) ? palette.subtitle : palette.title,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RecipeProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = _DetailPalette.fromBrightness(isDark);
    final isFav = provider.isFavorite(_recipe.id);
    final isCachedComplete = provider.recentCache.any(
      (r) => r.id == _recipe.id && r.hasCompleteDetails,
    );
    final isOfflineReady =
        _recipe.hasCompleteDetails &&
        (_recipe.isLocalKos || isFav || isCachedComplete);
    final notes = provider.notesForRecipe(_recipe.id);
    final steps = _steps;

    return Scaffold(
      backgroundColor: palette.scaffoldBg,
      appBar: AppBar(
        backgroundColor: palette.scaffoldBg,
        foregroundColor: palette.title,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Detail Resep',
          style: TextStyle(fontWeight: FontWeight.w800, color: palette.title),
        ),
        actions: [
          IconButton(
            tooltip: isFav ? 'Hapus Favorit' : 'Simpan Favorit',
            onPressed: _toggleFavorite,
            icon: Icon(
              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFav ? const Color(0xFFE53935) : palette.title,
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
                    fontWeight: FontWeight.w800,
                    color: palette.title,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (_recipe.category.isNotEmpty)
                      _metaChip(
                        icon: Icons.category_outlined,
                        label: _recipe.category,
                        palette: palette,
                      ),
                    if (_recipe.area.isNotEmpty)
                      _metaChip(
                        icon: Icons.public_rounded,
                        label: _recipe.area,
                        palette: palette,
                      ),
                    if (_recipe.estimatedPrice > 0)
                      _metaChip(
                        icon: Icons.payments_outlined,
                        label:
                            'Est. ${PriceFormatter.formatRupiah(_recipe.estimatedPrice)}',
                        palette: palette,
                        highlight: true,
                      ),
                    if (isOfflineReady)
                      _metaChip(
                        icon: Icons.offline_pin_rounded,
                        label: 'Tersedia offline',
                        palette: palette,
                        highlight: true,
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: palette.cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: palette.cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Catatanku',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: palette.title,
                        ),
                      ),
                      for (final note in notes.take(3))
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            '• ${note.noteText}',
                            style: TextStyle(color: palette.title),
                          ),
                        ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          for (final label in const [
                            'Ganti bahan',
                            'Porsi',
                            'Rasa',
                          ])
                            ActionChip(
                              backgroundColor: palette.inputBg,
                              side: BorderSide(color: palette.cardBorder),
                              avatar: Icon(
                                Icons.add_rounded,
                                size: 16,
                                color: palette.brand,
                              ),
                              label: Text(
                                label,
                                style: TextStyle(
                                  color: palette.title,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onPressed: () => _quickNote(label),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: palette.brand,
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                          ),
                          onPressed: _openNotes,
                          child: Text(
                            notes.isNotEmpty
                                ? 'Kelola catatan (${notes.length})'
                                : 'Tulis catatan lengkap',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (_isLoadingDetail)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(color: palette.brand),
                          const SizedBox(height: 10),
                          Text(
                            'Memuat detail resep...',
                            style: TextStyle(color: palette.subtitle),
                          ),
                        ],
                      ),
                    ),
                  )
                else ...[
                  if (_detailError != null && !_recipe.hasCompleteDetails) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: palette.chipBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: palette.brand.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.wifi_off_rounded,
                                size: 20,
                                color: palette.brand,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _detailError!,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: palette.title,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: palette.brand,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: _loadFullDetails,
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: const Text('Muat Ulang Detail'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  _checklist(
                    'Daftar Bahan',
                    _recipe.ingredients,
                    _checkedIngredients,
                    palette,
                  ),
                  const SizedBox(height: 12),
                  _checklist('Langkah Memasak', steps, _checkedSteps, palette),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailPalette {
  final Color scaffoldBg;
  final Color inputBg;
  final Color cardBg;
  final Color cardBorder;
  final Color brand;
  final Color title;
  final Color subtitle;
  final Color chipBg;

  const _DetailPalette({
    required this.scaffoldBg,
    required this.inputBg,
    required this.cardBg,
    required this.cardBorder,
    required this.brand,
    required this.title,
    required this.subtitle,
    required this.chipBg,
  });

  factory _DetailPalette.fromBrightness(bool isDark) {
    if (isDark) {
      return const _DetailPalette(
        scaffoldBg: Color(0xFF1A1412),
        inputBg: Color(0xFF261E1A),
        cardBg: Color(0xFF2B201A),
        cardBorder: Color(0xFF3E3028),
        brand: Color(0xFFC97848),
        title: Color(0xFFFFF1E6),
        subtitle: Color(0xFFD2BBAF),
        chipBg: Color(0xFF422E23),
      );
    }
    return const _DetailPalette(
      scaffoldBg: Color(0xFFFFF9F4),
      inputBg: Colors.white,
      cardBg: Color(0xFFFDF0E6),
      cardBorder: Color(0xFFEEDCD0),
      brand: Color(0xFF8D4B28),
      title: Color(0xFF3E271E),
      subtitle: Color(0xFF7B5C4E),
      chipBg: Color(0xFFFDE5D4),
    );
  }
}
