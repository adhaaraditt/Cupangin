import 'package:flutter/material.dart';
import '../data/cart_manager.dart';
import '../theme/cupangin_theme.dart';
import '../widgets/cupangin_headers.dart';
import '../widgets/cupangin_popups.dart';
import '../widgets/cupangin_widgets.dart';
import 'cart_screen.dart';
import 'catalog_screen.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

class MainNavigation extends StatefulWidget {
  final int initialIndex;
  final bool showInitialSkeleton;

  const MainNavigation({
    super.key,
    this.initialIndex = 0,
    this.showInitialSkeleton = false,
  });

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  late int _currentIndex;
  String _selectedCatalogFilter = 'All';

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    CartManager().addListener(_handleCartChange);
  }

  @override
  void dispose() {
    CartManager().removeListener(_handleCartChange);
    super.dispose();
  }

  void _handleCartChange() {
    if (mounted) {
      setState(() {});
    }
  }

  void _switchTab(int index) {
    if (_currentIndex == index) return;
    setState(() {
      _currentIndex = index;
    });
  }

  void _openCatalogWithFilter(String category) {
    setState(() {
      _selectedCatalogFilter = category;
      _currentIndex = 1;
    });
  }

  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfileScreen(
          onNavigateTab: (tabIndex) {
            Navigator.pop(context);
            _switchTab(tabIndex);
          },
        ),
      ),
    );
  }

  void _openSavedPushed() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FavoritesScreen(
          showBackButton: true,
          onNavigateTab: (tabIndex) {
            Navigator.pop(context);
            _switchTab(tabIndex);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        showInitialSkeleton: widget.showInitialSkeleton,
        onCategorySelected: _openCatalogWithFilter,
        onOpenSaved: _openSavedPushed,
        onOpenOrders: () => _switchTab(3),
        onOpenProfile: _openProfile,
      ),
      CatalogScreen(
        initialFilter: _selectedCatalogFilter,
        onFilterChanged: (filter) {
          _selectedCatalogFilter = filter;
        },
        onOpenProfile: _openProfile,
      ),
      FavoritesScreen(
        showBackButton: false,
        onNavigateTab: _switchTab,
      ),
      CartScreen(
        onExploreTap: () => _switchTab(1),
      ),
    ];

    return Scaffold(
      backgroundColor: CupanginColors.background,
      body: Stack(
        children: [
          IndexedStack(
            index: _currentIndex,
            children: screens,
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: CupanginFloatingNavBar(
              currentIndex: _currentIndex,
              cartCount: CartManager().items.length,
              onTap: _switchTab,
            ),
          ),
        ],
      ),
    );
  }
}

class ChatsScreen extends StatelessWidget {
  const ChatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CupanginColors.background,
      body: SafeArea(
        child: Column(
          children: [
            CupanginDetailHeader(
              title: 'Messages',
              onBack: () => Navigator.pop(context),
              onTrailingTap: () {
                showCupanginPopup<void>(
                  context: context,
                  icon: Icons.chat_bubble_outline_rounded,
                  title: 'Breeder Chat',
                  message:
                      'Start a chat from any Betta Details page to request live health videos or custom shipping.',
                  primaryLabel: 'Got it',
                );
              },
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 76,
                        height: 76,
                        decoration: const BoxDecoration(
                          color: CupanginColors.surfaceSubtle,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 34,
                          color: CupanginColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No messages yet',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: CupanginColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Chat directly with verified Cupangin breeders about health videos, shipping, and contest grades.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: CupanginColors.textSecondary,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}