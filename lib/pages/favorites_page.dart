import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/recipe_provider.dart';
import '../utils/dapur_kos_ui.dart';
import '../utils/price_formatter.dart';
import '../widgets/recipe_image.dart';
import 'recipe_detail_page.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  String _selectedCategory = 'Semua';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RecipeProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = DapurKosPalette.fromBrightness(isDark);
    final favorites = provider.favorites;

    final categoryCounts = <String, int>{};
    for (final fav in favorites) {
      final cat = fav.category.trim().isEmpty ? 'Lainnya' : fav.category.trim();
      categoryCounts[cat] = (categoryCounts[cat] ?? 0) + 1;
    }

    final categories = <String>['Semua', ...categoryCounts.keys];
    final activeCategory = categories.contains(_selectedCategory)
        ? _selectedCategory
        : 'Semua';

    final filtered = activeCategory == 'Semua'
        ? favorites
        : favorites.where((f) {
            final cat = f.category.trim().isEmpty
                ? 'Lainnya'
                : f.category.trim();
            return cat == activeCategory;
          }).toList();

    final hasPending = provider.pendingCount > 0;

    return Scaffold(
      backgroundColor: palette.scaffoldBg,
      appBar: AppBar(
        backgroundColor: palette.scaffoldBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Resep Favorit',
          style: TextStyle(fontWeight: FontWeight.w800, color: palette.title),
        ),
        actions: [
          if (provider.isSyncing)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: palette.brand,
                  ),
                ),
              ),
            )
          else
            IconButton(
              tooltip: 'Sinkronkan ke Cloud',
              onPressed: provider.syncWithCloud,
              icon: Icon(Icons.sync_rounded, color: palette.brand),
            ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 6, 16, 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: hasPending ? palette.pendingBg : palette.syncedBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: (hasPending ? palette.pendingText : palette.syncedText)
                    .withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  hasPending
                      ? Icons.cloud_upload_outlined
                      : Icons.cloud_done_outlined,
                  size: 19,
                  color: hasPending ? palette.pendingText : palette.syncedText,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    hasPending
                        ? '${provider.pendingCount} favorit menunggu sinkron • ${provider.syncMessage}'
                        : provider.syncMessage,
                    style: TextStyle(
                      fontSize: 12.2,
                      fontWeight: FontWeight.w600,
                      color: palette.title,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (favorites.isNotEmpty)
            SizedBox(
              height: 40,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  final count = cat == 'Semua'
                      ? favorites.length
                      : (categoryCounts[cat] ?? 0);
                  final selected = cat == activeCategory;
                  return ChoiceChip(
                    avatar: Icon(
                      RecipeMetaHelper.iconForCategory(cat),
                      size: 15,
                      color: selected ? palette.brand : palette.subtitle,
                    ),
                    label: Text(
                      '$cat ($count)',
                      style: TextStyle(
                        fontSize: 12.4,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selected ? palette.brand : palette.subtitle,
                      ),
                    ),
                    selected: selected,
                    showCheckmark: false,
                    selectedColor: palette.chipBg,
                    backgroundColor: palette.inputBg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: selected ? palette.brand : palette.cardBorder,
                        width: selected ? 1.3 : 1,
                      ),
                    ),
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  );
                },
              ),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: palette.chipBg,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.favorite_border_rounded,
                              size: 46,
                              color: palette.brand,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            favorites.isEmpty
                                ? 'Belum ada resep favorit'
                                : 'Tidak ada favorit di kategori ini',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                              color: palette.title,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Buka salah satu resep lalu tekan ikon hati untuk menyimpannya agar tetap bisa dibaca saat offline.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.4,
                              color: palette.subtitle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final fav = filtered[index];
                      final isSynced = fav.syncStatus == 'synced';
                      final catLabel = fav.category.trim().isEmpty
                          ? 'Lainnya'
                          : fav.category.trim();
                      final meta = RecipeMetaHelper.metaById(fav.id);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Material(
                          color: palette.cardBg,
                          borderRadius: BorderRadius.circular(18),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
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
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: palette.cardBorder),
                              ),
                              child: Row(
                                children: [
                                  RecipeImage(
                                    path: fav.thumbnail,
                                    recipeId: fav.id,
                                    category: fav.category,
                                    width: 74,
                                    height: 74,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          fav.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w700,
                                            color: palette.title,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 4,
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 7,
                                                    vertical: 2.5,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: palette.chipBg,
                                                borderRadius:
                                                    BorderRadius.circular(999),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    RecipeMetaHelper.iconForCategory(
                                                      catLabel,
                                                    ),
                                                    size: 11,
                                                    color: palette.chipText,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    catLabel,
                                                    style: TextStyle(
                                                      fontSize: 10.8,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: palette.chipText,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            if (fav.estimatedPrice > 0)
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 7,
                                                      vertical: 2.5,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: palette.priceBg,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        999,
                                                      ),
                                                ),
                                                child: Text(
                                                  PriceFormatter.formatRupiah(
                                                    fav.estimatedPrice,
                                                  ),
                                                  style: TextStyle(
                                                    fontSize: 10.8,
                                                    fontWeight: FontWeight.w700,
                                                    color: palette.priceText,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 4,
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          children: [
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.schedule_rounded,
                                                  size: 13,
                                                  color: palette.subtitle,
                                                ),
                                                const SizedBox(width: 3),
                                                Text(
                                                  meta.duration,
                                                  style: TextStyle(
                                                    fontSize: 11.2,
                                                    color: palette.subtitle,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 7,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: isSynced
                                                    ? palette.syncedBg
                                                    : palette.pendingBg,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    isSynced
                                                        ? Icons
                                                              .check_circle_outline_rounded
                                                        : Icons
                                                              .schedule_send_rounded,
                                                    size: 11,
                                                    color: isSynced
                                                        ? palette.syncedText
                                                        : palette.pendingText,
                                                  ),
                                                  const SizedBox(width: 3),
                                                  Text(
                                                    isSynced
                                                        ? 'Synced'
                                                        : 'Pending',
                                                    style: TextStyle(
                                                      fontSize: 10.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: isSynced
                                                          ? palette.syncedText
                                                          : palette.pendingText,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Hapus Favorit',
                                    icon: Icon(
                                      Icons.delete_outline_rounded,
                                      color: palette.errorText,
                                    ),
                                    onPressed: () async {
                                      final removedName = fav.name;
                                      final shouldResetCat =
                                          activeCategory != 'Semua' &&
                                          (categoryCounts[activeCategory] ??
                                                  0) <=
                                              1;
                                      await provider.toggleFavorite(
                                        fav.toRecipeModel(),
                                      );
                                      if (shouldResetCat && mounted) {
                                        setState(
                                          () => _selectedCategory = 'Semua',
                                        );
                                      }
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(context)
                                        ..hideCurrentSnackBar()
                                        ..showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              '$removedName dihapus dari favorit.',
                                            ),
                                            behavior: SnackBarBehavior.floating,
                                            duration: const Duration(
                                              seconds: 2,
                                            ),
                                          ),
                                        );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
