import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'auth_gate.dart';
import 'firebase_options.dart';
import 'pages/login_page.dart';
import 'state/auth_provider.dart';

// TODO(Integrasi Minggu 1):
// Setelah feature/tasks (Dimas) dan feature/ui (Khaerul) di-merge ke main:
// 1. Import RecipeProvider, HomePage, SearchPage, FavoritesPage, ProfilePage.
// 2. Daftarkan RecipeProvider di MultiProvider.
// 3. Hubungkan themeMode MaterialApp ke RecipeProvider.themeMode.
// 4. Ganti _Week1RootShell dengan widget navigasi utama dari feature/ui.

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Inisialisasi Firebase ditunda/gagal: $e');
  }
  runApp(const DapurKosApp());
}

class DapurKosApp extends StatefulWidget {
  const DapurKosApp({super.key});

  @override
  State<DapurKosApp> createState() => _DapurKosAppState();
}

class _DapurKosAppState extends State<DapurKosApp> {
  // Sementara untuk menguji tema terang/gelap sebelum RecipeProvider tersedia.
  ThemeMode _previewThemeMode = ThemeMode.light;

  void _togglePreviewTheme(bool isDark) {
    setState(() {
      _previewThemeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  ThemeData _buildTheme(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFFD84315),
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: MaterialApp(
        title: 'DapurKos',
        debugShowCheckedModeBanner: false,
        theme: _buildTheme(Brightness.light),
        darkTheme: _buildTheme(Brightness.dark),
        themeMode: _previewThemeMode,
        home: AuthGate(
          bypassAuth: true,
          child: _Week1RootShell(
            isDarkMode: _previewThemeMode == ThemeMode.dark,
            onToggleTheme: _togglePreviewTheme,
          ),
        ),
      ),
    );
  }
}

/// Shell navigasi 4 tab sementara agar fondasi branch feature/firebase
/// langsung dapat dijalankan dan diuji sebelum merge feature/ui & feature/tasks.
class _Week1RootShell extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onToggleTheme;

  const _Week1RootShell({
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<_Week1RootShell> createState() => _Week1RootShellState();
}

class _Week1RootShellState extends State<_Week1RootShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final colorScheme = Theme.of(context).colorScheme;

    final pages = [
      _PlaceholderTab(
        icon: Icons.home_outlined,
        title: 'Beranda DapurKos',
        subtitle:
            'Fondasi proyek, MultiProvider, tema Material 3, dan Firebase '
            'dapurkos-ith-2026 siap. Menunggu merge HomePage dari feature/ui.',
      ),
      _PlaceholderTab(
        icon: Icons.search,
        title: 'Cari Resep (REST API)',
        subtitle:
            'Menunggu merge SearchPage, ApiService (GET TheMealDB & POST simulasi), '
            'dan SQLite cache dari feature/tasks.',
      ),
      _PlaceholderTab(
        icon: Icons.favorite_outline,
        title: 'Favorit Offline',
        subtitle:
            'Menunggu merge FavoritesPage dari feature/ui dan tabel SQLite '
            'favorites dari feature/tasks.',
      ),
      ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.cloud_done_outlined),
              title: const Text('Firebase dapurkos-ith-2026'),
              subtitle: const Text('AuthGate & kerangka login/register siap.'),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: SwitchListTile(
              secondary: Icon(
                widget.isDarkMode
                    ? Icons.dark_mode_outlined
                    : Icons.light_mode_outlined,
              ),
              title: const Text('Pratinjau Mode Gelap'),
              subtitle: const Text('Nanti dipindah ke RecipeProvider + SharedPreferences.'),
              value: widget.isDarkMode,
              onChanged: widget.onToggleTheme,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(
                auth.isLoggedIn
                    ? 'Sesi simulasi: ${auth.userName ?? auth.userEmail}'
                    : 'Belum login (bypassAuth aktif untuk Minggu 1)',
              ),
              subtitle: Text(auth.userEmail ?? 'Tekan tombol di bawah untuk uji form.'),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LoginPage(
                    onLoginSuccess: () => Navigator.pop(context),
                  ),
                ),
              );
            },
            icon: const Icon(Icons.login_rounded),
            label: const Text('Uji Halaman Login & Register'),
          ),
          if (auth.isLoggedIn) ...[
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => auth.logout(),
              child: const Text('Keluar dari Sesi Simulasi'),
            ),
          ],
        ],
      ),
    ];

    final titles = ['DapurKos', 'Cari Resep', 'Favorit', 'Profil & Fondasi'];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          titles[_selectedIndex],
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: colorScheme.primary,
          ),
        ),
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Cari',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_outline),
            activeIcon: Icon(Icons.favorite),
            label: 'Favorit',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _PlaceholderTab({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}