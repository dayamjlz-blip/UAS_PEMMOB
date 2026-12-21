import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../state/auth_provider.dart';
import '../state/recipe_provider.dart';
import 'submit_recipe_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Keluar dari Akun?'),
        content: const Text(
          'Data favorit dan catatan yang sudah disinkronkan tetap aman di Cloud Firestore.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (ok == true && context.mounted) {
      await context.read<AuthProvider>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<RecipeProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final token = provider.fcmToken;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil & Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                radius: 26,
                backgroundColor: colorScheme.primaryContainer,
                child: Icon(
                  Icons.person,
                  size: 28,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
              title: Text(
                auth.userName ?? 'Pengguna DapurKos',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                auth.userEmail ?? 'Belum login',
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(
                    provider.isDarkMode
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                  ),
                  title: const Text('Mode Gelap'),
                  subtitle: const Text('Tersimpan otomatis di SharedPreferences'),
                  value: provider.isDarkMode,
                  onChanged: provider.setDarkMode,
                ),
                const Divider(height: 1),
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
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.sync_rounded),
                  title: const Text('Sinkronisasi Cloud Firestore'),
                  subtitle: Text(
                    '${provider.syncMessage} (Pending: ${provider.pendingCount})',
                  ),
                  trailing: TextButton(
                    onPressed: provider.isSyncing ? null : provider.syncWithCloud,
                    child: const Text('Sync'),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.post_add_rounded),
                  title: const Text('Usulan Resep Hemat (POST API)'),
                  subtitle: Text(
                    '${provider.submittedDrafts.length} usulan tersimpan lokal',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SubmitRecipePage(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.notifications_active_outlined),
              title: const Text('Notifikasi FCM'),
              subtitle: Text(
                provider.lastNotificationTitle != null
                    ? '${provider.lastNotificationTitle}: ${provider.lastNotificationBody}'
                    : (token != null
                        ? 'Token siap (${token.length > 18 ? '${token.substring(0, 18)}...' : token})'
                        : 'Menunggu token perangkat Android / Play Services'),
              ),
              trailing: token == null
                  ? null
                  : IconButton(
                      tooltip: 'Salin Token FCM',
                      icon: const Icon(Icons.copy_rounded),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: token));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('FCM token disalin ke clipboard.'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () => _confirmLogout(context),
            icon: Icon(Icons.logout_rounded, color: colorScheme.error),
            label: Text(
              'Keluar dari Akun',
              style: TextStyle(color: colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }
}