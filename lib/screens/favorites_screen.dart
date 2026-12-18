import 'package:flutter/material.dart';
import '../data/cart_manager.dart';
import '../data/favorites_manager.dart';
import '../data/fish_data.dart';
import '../theme/cupangin_theme.dart';
import '../widgets/cupangin_motion.dart';
import '../widgets/cupangin_popups.dart';
import '../widgets/cupangin_widgets.dart';
import 'detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  final VoidCallback? onExploreTap;
  final VoidCallback? onOpenOrders;

  const FavoritesScreen({
    super.key,
    this.onExploreTap,
    this.onOpenOrders,
  });

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final FavoritesManager _favoritesManager = FavoritesManager();
  final CartManager _cartManager = CartManager();
  String _selectedFilter = 'All';

  static const List<String> _filters = ['All', 'Deals', 'Grade A++'];

  @override
  void initState() {
    super.initState();
    _favoritesManager.addListener(_refresh);
    _cartManager.addListener(_refresh);
  }

  @override
  void dispose() {
    _favoritesManager.removeListener(_refresh);
    _cartManager.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _toggleFavorite(Fish fish) {
    final willBeFav = !_favoritesManager.isFavorite(fish);
    _favoritesManager.toggleFavorite(fish);
    showCupanginToastPopup(
      context,
      message: willBeFav
          ? 'Added ${fish.name} to Favorites'
          : 'Removed from Favorites',
      icon: willBeFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
      iconColor:
          willBeFav ? CupanginColors.heartRed : CupanginColors.textOnDarkMuted,
    );
  }

  @override
  Widget build(BuildContext context) {
    final allFavorites = _favoritesManager.getFavoriteFish(fishList);
    final items = switch (_selectedFilter) {
      'Deals' => allFavorites.where((f) => f.discountLabel != null).toList(),
      'Grade A++' => allFavorites.where((f) => f.grade == 'Grade A++').toList(),
      _ => allFavorites,
    };
    final textScale = cupanginTextScale(context);
    final chipRowHeight = (40 + (textScale - 1.0) * 18).clamp(40.0, 62.0);
    final cardExtent = cupanginProductCardExtent(context);

    return Scaffold(
      backgroundColor: CupanginColors.pageBg,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Favorites',
                            style: Theme.of(context).textTheme.displaySmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${allFavorites.length} saved ${allFavorites.length == 1 ? 'betta' : 'bettas'}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: CupanginColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    CupanginCircleIconButton(
                      icon: Icons.search_rounded,
                      semanticLabel: 'Browse catalog',
                      onTap: () => widget.onExploreTap?.call(),
                    ),
                    const SizedBox(width: 8),
                    CupanginCircleIconButton(
                      icon: Icons.shopping_bag_outlined,
                      semanticLabel: 'Open orders bag',
                      showBadgeDot: _cartManager.items.isNotEmpty,
                      onTap: () => widget.onOpenOrders?.call(),
                    ),
                  ],
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: SizedBox(
                height: chipRowHeight,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _filters.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final label = _filters[index];
                    final selected = label == _selectedFilter;
                    return CupanginPressable(
                      onTap: () => setState(() => _selectedFilter = label),
                      child: AnimatedContainer(
                        duration: CupanginMotion.fast,
                        curve: CupanginMotion.easeOut,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected
                              ? CupanginColors.brandBlue
                              : Colors.white,
                          borderRadius: BorderRadius.circular(
                            CupanginRadius.pill,
                          ),
                          border: Border.all(
                            color: selected
                                ? CupanginColors.brandBlue
                                : CupanginColors.controlBorder,
                          ),
                        ),
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? Colors.white
                                : CupanginColors.textPrimary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            if (items.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
                  child: Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: CupanginColors.borderSubtle),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: const BoxDecoration(
                            color: CupanginColors.brandBlueTint,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.favorite_border_rounded,
                            size: 30,
                            color: CupanginColors.brandBlue,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'No favorite bettas yet',
                          style: TextStyle(
                            fontFamily: CupanginTheme.displayFontFamily,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: CupanginColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Tap the heart icon on any betta fish to save it here for quick access.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: CupanginColors.textSecondary,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 18),
                        ElevatedButton(
                          onPressed: widget.onExploreTap,
                          child: const Text('Explore Bettas'),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent: cardExtent,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final fish = items[index];
                      return CupanginStaggeredItem(
                        index: index,
                        child: CupanginEcomProductCard(
                          fish: fish,
                          isFavorite: _favoritesManager.isFavorite(fish),
                          onTap: () {
                            Navigator.push(
                              context,
                              cupanginPageRoute<void>(
                                DetailScreen(fish: fish),
                              ),
                            );
                          },
                          onToggleFavorite: () => _toggleFavorite(fish),
                        ),
                      );
                    },
                    childCount: items.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}