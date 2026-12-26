import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe_model.dart';
import '../state/recipe_provider.dart';
import 'recipe_detail_page.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<RecipeProvider>().markNotificationsRead();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RecipeProvider>();
    final items = provider.notifications;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi'),
        actions: [
          if (items.isNotEmpty)
            IconButton(
              tooltip: 'Hapus semua',
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: provider.clearNotifications,
            ),
        ],
      ),
      body: items.isEmpty
          ? const Center(child: Text('Belum ada notifikasi.'))
          : ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final recipeId = (item['recipeId'] ?? '').toString();
                return ListTile(
                  leading: const Icon(Icons.notifications_outlined),
                  title: Text((item['title'] ?? '').toString()),
                  subtitle: Text((item['body'] ?? '').toString()),
                  trailing: recipeId.isEmpty
                      ? null
                      : const Icon(Icons.chevron_right),
                  onTap: recipeId.isEmpty
                      ? null
                      : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RecipeDetailPage(
                                recipe: RecipeModel(
                                  id: recipeId,
                                  name: 'Resep',
                                  category: '',
                                  area: '',
                                  instructions: '',
                                  ingredients: const [],
                                  thumbnail: '',
                                ),
                              ),
                            ),
                          ),
                );
              },
            ),
    );
  }
}