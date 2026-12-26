import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/recipe_provider.dart';
import 'recipe_note_page.dart';

class AllNotesPage extends StatelessWidget {
  const AllNotesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final notes = context.watch<RecipeProvider>().notes;

    return Scaffold(
      appBar: AppBar(title: const Text('Catatan Saya')),
      body: notes.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Belum ada catatan. Buka resep lalu tekan "Ganti bahan", "Porsi", atau "Rasa".',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView.builder(
              itemCount: notes.length,
              itemBuilder: (context, index) {
                final note = notes[index];
                return ListTile(
                  leading: const Icon(Icons.sticky_note_2_outlined),
                  title: Text(note.recipeName),
                  subtitle: Text(
                    note.noteText,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RecipeNotePage(
                        recipeId: note.recipeId,
                        recipeName: note.recipeName,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}