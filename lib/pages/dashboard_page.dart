import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/auth_provider.dart';
import '../state/recipe_provider.dart';
import 'recipe_detail_page.dart';
import 'recipe_note_page.dart';
import 'submit_recipe_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  String _formatDate(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(dt.day)}/${two(dt.month)}/${dt.year} ${two(dt.hour)}:${two(dt.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<RecipeProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final token = provider.fcmToken;
    final recentFavorites = provider.favorites.take(3).toList();
    final recentNotes = provider.notes.take(3).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard DapurKos'),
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
              tooltip: 'Sinkronkan Data',
              onPressed: provider.syncWithCloud,
              icon: const Icon(Icons.sync_rounded),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await provider.reloadLocalData();
          await provider.syncWithCloud();
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ringkasan ${auth.userName ?? 'Anak Kos'}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onPrimaryContainer,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    auth.userEmail ?? 'Mode lokal',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onPrimaryContainer
                              .withValues(alpha: 0.85),
                        ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        provider.pendingCount > 0
                            ? Icons.cloud_upload_outlined
                            : Icons.cloud_done_outlined,
                        size: 18,
                        color: colorScheme.onPrimaryContainer,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          provider.syncMessage,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onPrimaryContainer,
                                    fontWeight: FontWeight.w500,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Statistik Aplikasi',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.45,
              children: [
                _StatCard(
                  icon: Icons.favorite_outline,
                  value: '${provider.favorites.length}',
                  label: 'Favorit',
                  subtitle: provider.pendingCount > 0
                      ? '${provider.pendingCount} pending sync'
                      : 'Semua synced',
                  color: colorScheme.primary,
                ),
                _StatCard(
                  icon: Icons.edit_note_rounded,
                  value: '${provider.notes.length}',
                  label: 'Catatan',
                  subtitle: 'Modifikasi pribadi',
                  color: colorScheme.secondary,
                ),
                _StatCard(
                  icon: Icons.offline_pin_outlined,
                  value: '${provider.recentCache.length}',
                  label: 'Cache Offline',
                  subtitle: 'Siap tanpa internet',
                  color: colorScheme.tertiary,
                ),
                _StatCard(
                  icon: Icons.post_add_rounded,
                  value: '${provider.submittedDrafts.length}',
                  label: 'Usulan Resep',
                  subtitle: 'Riwayat POST API',
                  color: Colors.teal,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Status Sistem',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 10),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.category_outlined),
                    title: const Text('Kategori Terakhir'),
                    trailing: Text(
                      provider.lastCategory,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.search_outlined),
                    title: const Text('Kata Kunci Terakhir'),
                    trailing: Text(
                      provider.lastSearchQuery.isEmpty
                          ? '-'
                          : provider.lastSearchQuery,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(
                      provider.isDarkMode
                          ? Icons.dark_mode_outlined
                          : Icons.light_mode_outlined,
                    ),
                    title: const Text('Tema Aktif'),
                    trailing: Text(
                      provider.isDarkMode ? 'Mode Gelap' : 'Mode Terang',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.notifications_active_outlined),
                    title: const Text('Notifikasi FCM'),
                    trailing: Text(
                      token != null ? 'Token Aktif' : 'Menunggu',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: token != null
                            ? Colors.green
                            : colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SubmitRecipePage()),
                );
              },
              icon: const Icon(Icons.add_circle_outline),
              label: const Text('Usulkan Resep Hemat Baru'),
            ),
            const SizedBox(height: 24),
            Text(
              'Favorit Terbaru',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 10),
            if (recentFavorites.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Belum ada resep favorit yang disimpan.'),
                ),
              )
            else
              ...recentFavorites.map(
                (fav) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        fav.thumbnail,
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          width: 48,
                          height: 48,
                          color: colorScheme.surfaceContainerHighest,
                          child: const Icon(Icons.fastfood_outlined),
                        ),
                      ),
                    ),
                    title: Text(
                      fav.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${fav.category.isEmpty ? 'Favorit' : fav.category} • ${fav.syncStatus}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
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
                ),
              ),
            const SizedBox(height: 20),
            Text(
              'Catatan Modifikasi Terbaru',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 10),
            if (recentNotes.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Belum ada catatan modifikasi pribadi.'),
                ),
              )
            else
              ...recentNotes.map(
                (note) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: colorScheme.secondaryContainer,
                      child: Icon(
                        Icons.sticky_note_2_outlined,
                        color: colorScheme.onSecondaryContainer,
                      ),
                    ),
                    title: Text(
                      note.recipeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${note.noteText}\n${_formatDate(note.updatedAt)}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    isThreeLine: true,
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RecipeNotePage(
                            recipeId: note.recipeId,
                            recipeName: note.recipeName,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final String subtitle;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(width: 8),
                Text(
                  value,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}