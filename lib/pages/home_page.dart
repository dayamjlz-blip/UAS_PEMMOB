import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe_model.dart';
import '../state/auth_provider.dart';
import '../state/recipe_provider.dart';
import '../widgets/recipe_image.dart';
import 'recipe_detail_page.dart';
import 'submit_recipe_page.dart';

class HomePage extends StatelessWidget {
  final void Function(String category) onSelectCategory;
  final VoidCallback onOpenSearchTab;

  const HomePage({
    super.key,
    required this.onSelectCategory,
    required this.onOpenSearchTab,
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<RecipeProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final displayName = auth.userName ?? 'Anak Kos';

    final colors = _DapurKosPalette.fromBrightness(isDark);
    final recentRecipes = provider.recentCache.take(5).toList();

    return Scaffold(
      backgroundColor: colors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: colors.scaffoldBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 16,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ChefHatIcon(color: colors.brand),
            const SizedBox(width: 8),
            Text(
              'DapurKos',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
                color: colors.brand,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Usulkan Resep Hemat',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SubmitRecipePage()),
              );
            },
            icon: Icon(
              Icons.add_circle_outline_rounded,
              color: colors.title,
              size: 26,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  tooltip: 'Status & Notifikasi',
                  onPressed: () => _showStatusSheet(context, colors),
                  icon: Icon(
                    Icons.notifications_outlined,
                    color: colors.title,
                    size: 26,
                  ),
                ),
                if (provider.pendingCount > 0 || provider.fcmToken != null)
                  Positioned(
                    top: 10,
                    right: 11,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: provider.pendingCount > 0
                            ? const Color(0xFFE53935)
                            : colors.accentWarm,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colors.scaffoldBg,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: colors.brand,
        onRefresh: provider.reloadLocalData,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
          children: [
            _HeroGreetingCard(
              displayName: displayName,
              colors: colors,
              isDark: isDark,
              onOpenSearchTab: onOpenSearchTab,
            ),
            const SizedBox(height: 22),
            _SectionHeaderRow(
              icon: Icons.local_fire_department_rounded,
              iconColor: colors.accentWarm,
              title: 'Kategori Populer',
              actionLabel: 'Lihat Semua',
              colors: colors,
              onAction: () => onSelectCategory('Semua'),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 88,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: provider.categories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = provider.categories[index];
                  final isSelected = category == provider.lastCategory;
                  return _CategoryCard(
                    category: category,
                    isSelected: isSelected,
                    colors: colors,
                    onTap: () => onSelectCategory(category),
                  );
                },
              ),
            ),
            const SizedBox(height: 22),
            _SectionHeaderRow(
              icon: Icons.star_rounded,
              iconColor: colors.accentAmber,
              title: 'Terakhir Dicari (Cache Offline)',
              actionLabel: 'Lihat Semua',
              colors: colors,
              onAction: onOpenSearchTab,
            ),
            const SizedBox(height: 12),
            if (recentRecipes.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colors.cardBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: colors.cardBorder),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.history_toggle_off_rounded,
                      size: 40,
                      color: colors.accentWarm,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Belum ada riwayat pencarian tersimpan.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: colors.title,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pilih kategori di atas atau buka tab Cari agar resep siap dibuka kapan saja secara offline.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: colors.subtitle,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...recentRecipes.map(
                (recipe) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _RecipeCacheCard(
                    recipe: recipe,
                    colors: colors,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RecipeDetailPage(recipe: recipe),
                        ),
                      );
                    },
                  ),
                ),
              ),
            const SizedBox(height: 8),
            _TipsBannerCard(
              colors: colors,
              onTapTips: () => _showTipsSheet(context, colors),
            ),
          ],
        ),
      ),
    );
  }

  void _showTipsSheet(BuildContext context, _DapurKosPalette colors) {
    const tips = [
      (
        title: 'Siapkan Bumbu Dasar Sekali Seminggu',
        desc:
            'Stok bawang merah, bawang putih, cabai, kecap manis, saus tiram, dan kaldu bubuk supaya masak apa pun jadi jauh lebih cepat.',
        icon: Icons.kitchen_outlined,
      ),
      (
        title: 'Rotasi Protein Murah & Tahan Lama',
        desc:
            'Andalkan telur, tempe, dan tahu sebagai lauk harian. Selain hemat, ketiga bahan ini gampang diolah jadi banyak variasi menu.',
        icon: Icons.egg_alt_outlined,
      ),
      (
        title: 'Manfaatkan Nasi Dingin Sisa Semalam',
        desc:
            'Jangan dibuang — nasi dingin justru paling pas untuk Nasi Goreng Kampung, Nasi Goreng Teri, atau Nasi Goreng Bawang.',
        icon: Icons.rice_bowl_outlined,
      ),
      (
        title: 'Maksimalkan Magic Com',
        desc:
            'Kalau belum punya kompor, magic com cukup untuk merebus telur, ayam suwir, sayur bening, hingga Soto Ayam Simpel.',
        icon: Icons.soup_kitchen_outlined,
      ),
      (
        title: 'Simpan Resep Favorit untuk Offline',
        desc:
            'Tekan ikon hati pada menu andalanmu agar bahan dan langkah memasak tetap bisa dibaca saat kuota habis.',
        icon: Icons.offline_pin_outlined,
      ),
    ];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.scaffoldBg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.cardBorder,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: colors.chipBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.lightbulb_rounded,
                        color: colors.accentAmber,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Tips Hemat untuk Anak Kos',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: colors.title,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: Icon(Icons.close_rounded, color: colors.subtitle),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      children: tips.map((tip) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colors.cardBg,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: colors.cardBorder),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: colors.chipBg,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  tip.icon,
                                  size: 18,
                                  color: colors.brand,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tip.title,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                        color: colors.title,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      tip.desc,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        height: 1.35,
                                        color: colors.subtitle,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.brand,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () => Navigator.pop(sheetContext),
                  child: const Text(
                    'Siap Masak!',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showStatusSheet(BuildContext context, _DapurKosPalette colors) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.scaffoldBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final provider = sheetContext.watch<RecipeProvider>();
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.cardBorder,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Status & Notifikasi DapurKos',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: colors.title,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.cardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.cardBorder),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        provider.pendingCount > 0
                            ? Icons.cloud_upload_outlined
                            : Icons.cloud_done_outlined,
                        color: provider.pendingCount > 0
                            ? colors.accentWarm
                            : const Color(0xFF2E7D32),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          provider.syncMessage,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: colors.title,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _MiniInfoTile(
                        label: 'Favorit',
                        value: '${provider.favorites.length}',
                        colors: colors,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MiniInfoTile(
                        label: 'Catatan',
                        value: '${provider.notes.length}',
                        colors: colors,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MiniInfoTile(
                        label: 'Offline',
                        value: '${provider.recentCache.length}',
                        colors: colors,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Notifikasi FCM: ${provider.fcmToken != null ? "Token Aktif" : "Menunggu"}',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: colors.subtitle,
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.brand,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed:
                      provider.isSyncing ? null : () => provider.syncWithCloud(),
                  icon: provider.isSyncing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.sync_rounded),
                  label: Text(
                    provider.isSyncing
                        ? 'Menyinkronkan...'
                        : 'Sinkronkan Sekarang',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HeroGreetingCard extends StatelessWidget {
  final String displayName;
  final _DapurKosPalette colors;
  final bool isDark;
  final VoidCallback onOpenSearchTab;

  const _HeroGreetingCard({
    required this.displayName,
    required this.colors,
    required this.isDark,
    required this.onOpenSearchTab,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 14, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF3E291F), Color(0xFF2D1F19)]
              : const [Color(0xFFFDE4D0), Color(0xFFFCE9DA)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colors.bannerBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, $displayName!',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 21,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                        color: colors.title,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Bingung masak apa hari ini? Cari resep sederhana dari bahan yang ada, simpan favorit untuk dibuka offline.',
                      style: TextStyle(
                        fontSize: 12.8,
                        height: 1.4,
                        color: colors.subtitle,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _ChefMascotBadge(colors: colors, isDark: isDark),
            ],
          ),
          const SizedBox(height: 16),
          Material(
            color: colors.brand,
            borderRadius: BorderRadius.circular(999),
            elevation: 0,
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: onOpenSearchTab,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Cari Resep Sekarang',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChefMascotBadge extends StatelessWidget {
  final _DapurKosPalette colors;
  final bool isDark;

  const _ChefMascotBadge({
    required this.colors,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 90,
      height: 92,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 2,
            left: 2,
            child: Icon(
              Icons.auto_awesome_rounded,
              size: 16,
              color: colors.accentAmber,
            ),
          ),
          Positioned(
            bottom: 4,
            right: 2,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF4D3528) : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: colors.bannerBorder),
              ),
              alignment: Alignment.center,
              child: const Text('🍳', style: TextStyle(fontSize: 12)),
            ),
          ),
          Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF523628)
                  : Colors.white.withValues(alpha: 0.72),
              shape: BoxShape.circle,
              border: Border.all(color: colors.bannerBorder, width: 1.5),
            ),
            alignment: Alignment.center,
            // Jika nanti punya file ilustrasi sendiri, ganti Text di bawah
            // menjadi Image.asset('assets/icons/chef_mascot.png', fit: BoxFit.contain).
            child: const Text('👩‍🍳', style: TextStyle(fontSize: 44)),
          ),
        ],
      ),
    );
  }
}

class _ChefHatIcon extends StatelessWidget {
  final Color color;

  const _ChefHatIcon({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.soup_kitchen_rounded,
        size: 20,
        color: color,
      ),
    );
  }
}

class _SectionHeaderRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String actionLabel;
  final _DapurKosPalette colors;
  final VoidCallback onAction;

  const _SectionHeaderRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.actionLabel,
    required this.colors,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 22),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              color: colors.title,
            ),
          ),
        ),
        const SizedBox(width: 6),
        InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onAction,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  actionLabel,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: colors.brand,
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: colors.brand,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final String category;
  final bool isSelected;
  final _DapurKosPalette colors;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.category,
    required this.isSelected,
    required this.colors,
    required this.onTap,
  });

  IconData _iconForCategory(String name) {
    switch (name.trim().toLowerCase()) {
      case 'semua':
        return Icons.rice_bowl_outlined;
      case 'lauk hemat':
        return Icons.home_outlined;
      case 'sayur':
        return Icons.eco_outlined;
      case 'berkuah':
        return Icons.soup_kitchen_outlined;
      case 'mi & nasi':
        return Icons.ramen_dining_outlined;
      default:
        return Icons.restaurant_menu_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? colors.chipBg : colors.cardBg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          width: 78,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? colors.brand : colors.cardBorder,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isSelected
                      ? colors.brand.withValues(alpha: 0.14)
                      : colors.chipBg.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(
                  _iconForCategory(category),
                  size: 22,
                  color: colors.brand,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                category,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.2,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? colors.brand : colors.title,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecipeCacheCard extends StatelessWidget {
  final RecipeModel recipe;
  final _DapurKosPalette colors;
  final VoidCallback onTap;

  const _RecipeCacheCard({
    required this.recipe,
    required this.colors,
    required this.onTap,
  });

  ({String duration, String portion}) _metaForRecipe(RecipeModel item) {
    switch (item.id) {
      case 'kos_001': // Nasi Goreng Kampung Anak Kos
        return (duration: '15 menit', portion: '1 porsi');
      case 'kos_002': // Telur Dadar Krispi Warteg
        return (duration: '15 menit', portion: '1 porsi');
      case 'kos_003': // Tumis Kangkung Terasi Simpel
        return (duration: '10 menit', portion: '2 porsi');
      case 'kos_004': // Sop Tahu Bakso Bening
        return (duration: '15 menit', portion: '2 porsi');
      case 'kos_005': // Indomie Nyemek Kuah Kental
        return (duration: '10 menit', portion: '1 porsi');
      case 'kos_006': // Ayam Kecap Anak Kos
        return (duration: '25 menit', portion: '2 porsi');
      case 'kos_007': // Tempe Orek Kecap Pedas
        return (duration: '15 menit', portion: '2 porsi');
      case 'kos_008': // Sayur Bening Bayam Jagung
        return (duration: '10 menit', portion: '2 porsi');
      case 'kos_009': // Soto Ayam Simpel Magic Com
        return (duration: '25 menit', portion: '2 porsi');
      case 'kos_010': // Telur Balado Praktis
        return (duration: '20 menit', portion: '2 porsi');
      case 'kos_011': // Nasi Telur Kecap
        return (duration: '10 menit', portion: '1 porsi');
      case 'kos_012': // Tumis Sosis Kentang
        return (duration: '20 menit', portion: '2 porsi');
      case 'kos_013': // Tahu Crispy Sambal Kecap
        return (duration: '15 menit', portion: '2 porsi');
      case 'kos_014': // Mi Goreng Sayur
        return (duration: '15 menit', portion: '1 porsi');
      case 'kos_015': // Perkedel Tahu
        return (duration: '15 menit', portion: '2 porsi');
      case 'kos_016': // Sayur Sop Ekonomis
        return (duration: '20 menit', portion: '2 porsi');
      case 'kos_017': // Tempe Orek Pedas
        return (duration: '20 menit', portion: '2 porsi');
      case 'kos_018': // Telur Dadar Daun Bawang
        return (duration: '10 menit', portion: '1 porsi');
      case 'kos_019': // Nasi Goreng Teri
        return (duration: '15 menit', portion: '1 porsi');
      case 'kos_020': // Tumis Kangkung
        return (duration: '10 menit', portion: '2 porsi');
      case 'kos_021': // Ayam Suwir Kecap
        return (duration: '25 menit', portion: '2 porsi');
      case 'kos_022': // Bihun Goreng
        return (duration: '15 menit', portion: '2 porsi');
      case 'kos_023': // Nasi Goreng Bawang
        return (duration: '10 menit', portion: '1 porsi');
      default:
        return (duration: '15 menit', portion: '1 porsi');
    }
  }

  @override
  Widget build(BuildContext context) {
    final meta = _metaForRecipe(recipe);

    return Material(
      color: colors.cardBg,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colors.cardBorder),
          ),
          child: Row(
            children: [
              RecipeImage(
                path: recipe.thumbnail,
                recipeId: recipe.id,
                category: recipe.category,
                width: 88,
                height: 68,
                borderRadius: BorderRadius.circular(12),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: colors.title,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: colors.chipBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            recipe.category.isEmpty
                                ? 'Menu Kos'
                                : recipe.category,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: colors.chipText,
                            ),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              size: 13.5,
                              color: colors.subtitle,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              meta.duration,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: colors.subtitle,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.person_outline_rounded,
                              size: 14,
                              color: colors.subtitle,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              meta.portion,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: colors.subtitle,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                color: colors.subtitle,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TipsBannerCard extends StatelessWidget {
  final _DapurKosPalette colors;
  final VoidCallback onTapTips;

  const _TipsBannerCard({
    required this.colors,
    required this.onTapTips,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: colors.tipsBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.bannerBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colors.accentAmber.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.lightbulb_rounded,
              color: colors.accentAmber,
              size: 24,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tips Hemat untuk Anak Kos!',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: colors.title,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Masak dengan bahan sederhana, tetap lezat dan bergizi.',
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.3,
                    color: colors.subtitle,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: colors.brand,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: onTapTips,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Lihat Tips',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniInfoTile extends StatelessWidget {
  final String label;
  final String value;
  final _DapurKosPalette colors;

  const _MiniInfoTile({
    required this.label,
    required this.value,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: colors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: colors.brand,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              color: colors.subtitle,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _DapurKosPalette {
  final Color scaffoldBg;
  final Color cardBg;
  final Color cardBorder;
  final Color bannerBorder;
  final Color tipsBg;
  final Color brand;
  final Color title;
  final Color subtitle;
  final Color chipBg;
  final Color chipText;
  final Color accentWarm;
  final Color accentAmber;

  const _DapurKosPalette({
    required this.scaffoldBg,
    required this.cardBg,
    required this.cardBorder,
    required this.bannerBorder,
    required this.tipsBg,
    required this.brand,
    required this.title,
    required this.subtitle,
    required this.chipBg,
    required this.chipText,
    required this.accentWarm,
    required this.accentAmber,
  });

  factory _DapurKosPalette.fromBrightness(bool isDark) {
    if (isDark) {
      return const _DapurKosPalette(
        scaffoldBg: Color(0xFF1A1412),
        cardBg: Color(0xFF261E1A),
        cardBorder: Color(0xFF3E3028),
        bannerBorder: Color(0xFF4F382B),
        tipsBg: Color(0xFF31241D),
        brand: Color(0xFFC97848),
        title: Color(0xFFFFF1E6),
        subtitle: Color(0xFFD2BBAF),
        chipBg: Color(0xFF422E23),
        chipText: Color(0xFFF6B589),
        accentWarm: Color(0xFFEC8A4B),
        accentAmber: Color(0xFFF4B64B),
      );
    }
    return const _DapurKosPalette(
      scaffoldBg: Color(0xFFFFF9F4),
      cardBg: Colors.white,
      cardBorder: Color(0xFFEEDCD0),
      bannerBorder: Color(0xFFF0CEB5),
      tipsBg: Color(0xFFFDEADA),
      brand: Color(0xFF8D4B28),
      title: Color(0xFF3E271E),
      subtitle: Color(0xFF7B5C4E),
      chipBg: Color(0xFFFDE5D4),
      chipText: Color(0xFFA45328),
      accentWarm: Color(0xFFD96B27),
      accentAmber: Color(0xFFDC852B),
    );
  }
}