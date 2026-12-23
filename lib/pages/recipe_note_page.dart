import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe_note_model.dart';
import '../state/recipe_provider.dart';

class RecipeNotePage extends StatefulWidget {
  final String recipeId;
  final String recipeName;

  const RecipeNotePage({
    super.key,
    required this.recipeId,
    required this.recipeName,
  });

  @override
  State<RecipeNotePage> createState() => _RecipeNotePageState();
}

class _RecipeNotePageState extends State<RecipeNotePage> {
  Stream<List<RecipeNoteModel>>? _notesStream;

  @override
  void initState() {
    super.initState();
    _notesStream = context.read<RecipeProvider>().notesStream();
  }

  String _formatDate(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(dt.day)}/${two(dt.month)}/${dt.year} ${two(dt.hour)}:${two(dt.minute)}';
  }

  Future<void> _openEditor(
    BuildContext context, {
    RecipeNoteModel? existing,
  }) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _NoteEditorDialog(
        title: existing == null ? 'Tambah Catatan' : 'Edit Catatan',
        initialText: existing?.noteText ?? '',
      ),
    );

    if (result == null || result.trim().isEmpty || !context.mounted) return;

    await context.read<RecipeProvider>().saveNote(
          id: existing?.id,
          recipeId: widget.recipeId,
          recipeName: widget.recipeName,
          noteText: result,
        );

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          existing == null ? 'Catatan ditambahkan.' : 'Catatan diperbarui.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RecipeProvider>();
    final colorScheme = Theme.of(context).colorScheme;

    return StreamBuilder<List<RecipeNoteModel>>(
      stream: _notesStream,
      builder: (context, snapshot) {
        final notes = snapshot.data
                ?.where((n) => n.recipeId == widget.recipeId)
                .toList() ??
            provider.notesForRecipe(widget.recipeId);

        return Scaffold(
          appBar: AppBar(title: const Text('Catatan Modifikasi')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openEditor(context),
            icon: const Icon(Icons.add),
            label: const Text('Tambah'),
          ),
          body: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                color: colorScheme.primaryContainer.withValues(alpha: 0.45),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.recipeName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Catat substitusi bahan hemat, takaran porsi kos, atau bumbu favoritmu.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: notes.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.note_add_outlined,
                                size: 56,
                                color: colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Belum ada catatan modifikasi',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Tekan tombol Tambah di bawah untuk menulis catatan pribadimu.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: colorScheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                        itemCount: notes.length,
                        itemBuilder: (context, index) {
                          final note = notes[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    note.noteText,
                                    style: const TextStyle(height: 1.4),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        _formatDate(note.updatedAt),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: colorScheme.onSurfaceVariant,
                                            ),
                                      ),
                                      Row(
                                        children: [
                                          IconButton(
                                            tooltip: 'Edit',
                                            icon: const Icon(Icons.edit_outlined),
                                            onPressed: () =>
                                                _openEditor(context, existing: note),
                                          ),
                                          IconButton(
                                            tooltip: 'Hapus',
                                            icon: Icon(
                                              Icons.delete_outline,
                                              color: colorScheme.error,
                                            ),
                                            onPressed: () async {
                                              await provider.deleteNote(note.id);
                                              if (!context.mounted) return;
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                const SnackBar(
                                                  content: Text('Catatan dihapus.'),
                                                  behavior:
                                                      SnackBarBehavior.floating,
                                                ),
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NoteEditorDialog extends StatefulWidget {
  final String title;
  final String initialText;

  const _NoteEditorDialog({
    required this.title,
    required this.initialText,
  });

  @override
  State<_NoteEditorDialog> createState() => _NoteEditorDialogState();
}

class _NoteEditorDialogState extends State<_NoteEditorDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        maxLines: 4,
        autofocus: true,
        decoration: const InputDecoration(
          hintText: 'Contoh: Ganti mentega pakai margarin hemat, tambah cabai rawit...',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            final text = _controller.text.trim();
            if (text.isEmpty) return;
            Navigator.pop(context, text);
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}