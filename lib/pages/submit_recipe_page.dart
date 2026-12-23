import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe_model.dart';
import '../state/recipe_provider.dart';
import 'recipe_detail_page.dart';

class SubmitRecipePage extends StatefulWidget {
  const SubmitRecipePage({super.key});

  @override
  State<SubmitRecipePage> createState() => _SubmitRecipePageState();
}

class _SubmitRecipePageState extends State<SubmitRecipePage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _ingredientsController = TextEditingController();
  final _instructionsController = TextEditingController();

  String _selectedCategory = 'Chicken';
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _ingredientsController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final draft = await context.read<RecipeProvider>().submitProposal(
            title: _titleController.text,
            category: _selectedCategory,
            ingredients: _ingredientsController.text,
            instructions: _instructionsController.text,
          );

      if (!mounted) return;
      _titleController.clear();
      _ingredientsController.clear();
      _instructionsController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            draft['sent'] == true
                ? 'Resep disimpan dan usulan terkirim.'
                : 'Resep disimpan. Belum terkirim, coba lagi saat online.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  RecipeModel _toRecipe(Map<String, dynamic> draft) => RecipeModel(
        id: (draft['localId'] ?? 'user_${draft['id']}').toString(),
        name: (draft['title'] ?? '').toString(),
        category: (draft['category'] ?? '').toString(),
        area: 'Buatanku',
        instructions: (draft['instructions'] ?? '').toString(),
        ingredients: (draft['ingredients'] ?? '')
            .toString()
            .split(RegExp(r'[\n,]'))
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        thumbnail: '',
      );

  Future<void> _confirmDelete(Map<String, dynamic> draft) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus resep ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await context.read<RecipeProvider>().deleteDraft(draft);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RecipeProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    // 'Semua' adalah filter, bukan kategori resep.
    final categories =
        provider.categories.where((c) => c != 'Semua').toList();
    final safeCategory =
        categories.contains(_selectedCategory) ? _selectedCategory : categories.first;

    return Scaffold(
      appBar: AppBar(title: const Text('Resep Buatanku')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: colorScheme.onSecondaryContainer,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Tulis resepmu sendiri. Resep disimpan di HP ini dan diusulkan ke server simulasi.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSecondaryContainer,
                        ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _titleController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Nama Resep',
                    hintText: 'Mis. Nasi Goreng Telur Kecap Kos',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama resep wajib diisi.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  key: ValueKey(safeCategory),
                  initialValue: safeCategory,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedCategory = value);
                    }
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _ingredientsController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Daftar Bahan',
                    hintText: '1 piring nasi, 1 butir telur, 2 siung bawang putih...',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Daftar bahan wajib diisi.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _instructionsController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Langkah Memasak',
                    hintText: '1. Tumis bawang sampai harum...\n2. Masukkan telur...',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Langkah memasak wajib diisi.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _isSubmitting ? null : _submit,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded),
                  label: Text(
                    _isSubmitting ? 'Mengirim...' : 'Kirim Usulan (POST)',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Text(
            'Resep Tersimpan (${provider.submittedDrafts.length})',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 10),
          if (provider.submittedDrafts.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Belum ada resep buatanmu.'),
              ),
            )
          else
            ...provider.submittedDrafts.map((draft) {
              final sent = draft['sent'] != false;
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text((draft['title'] ?? '-').toString()),
                  subtitle: Text(
                    '${draft['category'] ?? '-'} • ${sent ? 'Terkirim' : 'Belum terkirim'}',
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RecipeDetailPage(recipe: _toRecipe(draft)),
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!sent)
                        IconButton(
                          tooltip: 'Kirim ulang',
                          icon: const Icon(Icons.refresh),
                          onPressed: () => provider.sendDraft(draft),
                        ),
                      IconButton(
                        tooltip: 'Hapus',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _confirmDelete(draft),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}