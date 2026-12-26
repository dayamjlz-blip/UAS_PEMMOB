import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../state/auth_provider.dart';
import '../state/recipe_provider.dart';
import 'all_notes_page.dart';
import 'notifications_page.dart';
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
                  value: provider.isDarkMode,
                  onChanged: provider.setDarkMode,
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
                  title: const Text('Cadangan data'),
                  subtitle: Text(
                    provider.pendingCount > 0
                        ? '${provider.pendingCount} favorit menunggu internet'
                        : 'Favorit sudah dicadangkan',
                  ),
                  trailing: TextButton(
                    onPressed: provider.isSyncing ? null : provider.syncWithCloud,
                    child: const Text('Cadangkan'),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.sticky_note_2_outlined),
                  title: const Text('Catatan Saya'),
                  subtitle: Text('${provider.notes.length} catatan'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AllNotesPage()),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.post_add_rounded),
                  title: const Text('Resep Buatanku'),
                  subtitle: Text(
                    '${provider.submittedDrafts.length} resep tersimpan',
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
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.notifications_active_outlined),
                  title: const Text('Notifikasi'),
                  subtitle: Text('${provider.unreadCount} belum dibaca'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NotificationsPage(),
                    ),
                  ),
                ),
                if (token != null)
                  ExpansionTile(
                    title: const Text('Untuk pengujian FCM'),
                    children: [
                      ListTile(
                        title: const Text('Salin token perangkat'),
                        trailing: const Icon(Icons.copy_rounded),
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: token));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('FCM token disalin.'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
              ],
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