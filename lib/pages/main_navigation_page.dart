import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/recipe_provider.dart';
import 'favorites_page.dart';
import 'home_page.dart';
import 'profile_page.dart';
import 'search_page.dart';

class MainNavigationPage extends StatefulWidget {
  final int initialIndex;

  const MainNavigationPage({super.key, this.initialIndex = 0});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  late int _selectedIndex;
  int _searchRequestVersion = 0;
  String? _requestedCategory;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  void _openSearchWithCategory(String category) {
    setState(() {
      _requestedCategory = category;
      _searchRequestVersion++;
      _selectedIndex = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final recipeProvider = context.watch<RecipeProvider>();
    final pendingBanner = recipeProvider.consumeNotificationBanner();

    if (pendingBanner != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(pendingBanner),
            behavior: SnackBarBehavior.floating,
          ),
        );
      });
    }

    final pages = [
      HomePage(
        onSelectCategory: _openSearchWithCategory,
        onOpenSearchTab: () => setState(() => _selectedIndex = 1),
      ),
      SearchPage(
        searchRequestVersion: _searchRequestVersion,
        requestedCategory: _requestedCategory,
      ),
      const FavoritesPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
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