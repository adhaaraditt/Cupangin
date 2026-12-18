import 'package:flutter/material.dart';
import '../data/cart_manager.dart';
import '../theme/cupangin_theme.dart';
import '../widgets/cupangin_motion.dart';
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
    if (mounted) setState(() {});
  }

  void _switchTab(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
  }

  void _openCatalog({String initialCategory = 'All', String initialQuery = ''}) {
    Navigator.push(
      context,
      cupanginPageRoute<void>(
        CatalogScreen(
          initialCategory: initialCategory,
          initialQuery: initialQuery,
          onOpenCart: () {
            Navigator.pop(context);
            _switchTab(1);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = CartManager().items.length;

    final screens = [
      HomeScreen(
        onOpenCatalog: (category, {String query = ''}) => _openCatalog(
          initialCategory: category,
          initialQuery: query,
        ),
        onOpenOrders: () => _switchTab(1),
        onOpenProfile: () => _switchTab(3),
      ),
      CartScreen(
        onExploreTap: () => _openCatalog(initialCategory: 'All'),
      ),
      FavoritesScreen(
        onExploreTap: () => _openCatalog(initialCategory: 'All'),
        onOpenOrders: () => _switchTab(1),
      ),
      ProfileScreen(
        onNavigateTab: _switchTab,
        onOpenCatalog: () => _openCatalog(initialCategory: 'All'),
      ),
    ];

    return Scaffold(
      backgroundColor: CupanginColors.pageBg,
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(
            top: BorderSide(color: CupanginColors.borderSubtle, width: 1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  _BottomNavItem(
                    label: 'Home',
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home_rounded,
                    isSelected: _currentIndex == 0,
                    onTap: () => _switchTab(0),
                  ),
                  _BottomNavItem(
                    label: 'Orders',
                    icon: Icons.inventory_2_outlined,
                    activeIcon: Icons.inventory_2_rounded,
                    isSelected: _currentIndex == 1,
                    badgeCount: cartCount,
                    onTap: () => _switchTab(1),
                  ),
                  _BottomNavItem(
                    label: 'Favorites',
                    icon: Icons.favorite_border_rounded,
                    activeIcon: Icons.favorite_rounded,
                    isSelected: _currentIndex == 2,
                    onTap: () => _switchTab(2),
                  ),
                  _BottomNavItem(
                    label: 'Profile',
                    icon: Icons.person_outline_rounded,
                    activeIcon: Icons.person_rounded,
                    isSelected: _currentIndex == 3,
                    onTap: () => _switchTab(3),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool isSelected;
  final int badgeCount;
  final VoidCallback onTap;

  const _BottomNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.isSelected,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected
        ? CupanginColors.brandBlue
        : CupanginColors.textMuted;

    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: badgeCount > 0 ? '$label, $badgeCount items' : label,
        child: CupanginPressable(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedScale(
                    scale: isSelected ? 1.06 : 1.0,
                    duration: CupanginMotion.fast,
                    curve: CupanginMotion.easeOut,
                    child: Icon(
                      isSelected ? activeIcon : icon,
                      size: 24,
                      color: color,
                    ),
                  ),
                  if (badgeCount > 0)
                    Positioned(
                      top: -4,
                      right: -8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1.5,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        decoration: BoxDecoration(
                          color: CupanginColors.brandBlue,
                          borderRadius: BorderRadius.circular(
                            CupanginRadius.pill,
                          ),
                          border: Border.all(color: Colors.white, width: 1.4),
                        ),
                        child: Center(
                          child: Text(
                            '$badgeCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              height: 1.0,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ChatsScreen extends StatelessWidget {
  const ChatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CupanginColors.pageBg,
      body: SafeArea(
        child: Column(
          children: [
            CupanginLightTopBar(
              title: 'Messages',
              onBack: () => Navigator.pop(context),
              trailingIcon: Icons.more_vert_rounded,
              trailingLabel: 'Chat help',
              onTrailingTap: () {
                showCupanginPopup<void>(
                  context: context,
                  icon: Icons.chat_bubble_outline_rounded,
                  title: 'Breeder Chat',
                  message:
                      'Chat with verified Cupangin breeders directly from any Betta Details page to request live health videos or oxygen shipping.',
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
                        width: 72,
                        height: 72,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 32,
                          color: CupanginColors.brandBlue,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No messages yet',
                        style: TextStyle(
                          fontFamily: CupanginTheme.displayFontFamily,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: CupanginColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Tap Chat Seller on any betta fish to ask about fins, age, or live arrival packaging.',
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