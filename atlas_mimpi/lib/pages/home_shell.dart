import 'package:flutter/material.dart';

import '../services/wishlist_store.dart';
import 'explore_page.dart';
import 'wishlist_page.dart';

/// Halaman induk dengan bottom navigation: Jelajah <-> Impianku.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  // IndexedStack menjaga state tiap tab (scroll & hasil pencarian tidak hilang).
  final _pages = const [ExplorePage(), WishlistPage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: ListenableBuilder(
        listenable: wishlistController,
        builder: (context, _) {
          final count = wishlistController.items.length;
          return NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.public_outlined),
                selectedIcon: Icon(Icons.public),
                label: 'Jelajah',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count'),
                  child: const Icon(Icons.bookmark_border),
                ),
                selectedIcon: Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count'),
                  child: const Icon(Icons.bookmark),
                ),
                label: 'Impianku',
              ),
            ],
          );
        },
      ),
    );
  }
}
