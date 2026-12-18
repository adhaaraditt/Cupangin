import 'package:flutter/material.dart';
import '../data/cart_manager.dart';
import '../data/favorites_manager.dart';
import '../data/fish_data.dart';
import '../data/user_session.dart';
import '../theme/cupangin_theme.dart';
import '../widgets/cupangin_motion.dart';
import '../widgets/cupangin_popups.dart';
import '../widgets/cupangin_widgets.dart';
import 'detail_screen.dart';

class _PromoSlide {
  final String title;
  final String subtitle;
  final String ctaLabel;
  final String imagePath;
  final String targetCategory;

  const _PromoSlide({
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.imagePath,
    required this.targetCategory,
  });
}

class _HomeCategory {
  final String label;
  final String filterKey;
  final IconData icon;

  const _HomeCategory(this.label, this.filterKey, this.icon);
}

class HomeScreen extends StatefulWidget {
  final void Function(String category, {String query})? onOpenCatalog;
  final VoidCallback? onOpenOrders;
  final VoidCallback? onOpenProfile;

  const HomeScreen({
    super.key,
    this.onOpenCatalog,
    this.onOpenOrders,
    this.onOpenProfile,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FavoritesManager _favoritesManager = FavoritesManager();
  final CartManager _cartManager = CartManager();
  final UserSession _userSession = UserSession();
  final TextEditingController _searchController = TextEditingController();
  final PageController _bannerController = PageController();

  String _selectedCategory = 'All';
  int _bannerIndex = 0;

  static const List<_HomeCategory> _homeCategories = [
    _HomeCategory('All Bettas', 'All', Icons.grid_view_rounded),
    _HomeCategory('Plakat', 'Plakat', Icons.shield_outlined),
    _HomeCategory('Halfmoon', 'Halfmoon', Icons.waves_rounded),
    _HomeCategory('Crowntail', 'Crowntail', Icons.auto_awesome_outlined),
    _HomeCategory('Koi', 'Koi', Icons.palette_outlined),
    _HomeCategory('Dumbo Ear', 'Dumbo Ear', Icons.water_drop_outlined),
  ];

  static const List<_PromoSlide> _promoSlides = [
    _PromoSlide(
      title: 'Get 30% OFF on\nShow Bettas!',
      subtitle: 'Limited time offer. Shop now!',
      ctaLabel: 'Shop Now',
      imagePath: 'assets/img/blue rim plakat.jpg',
      targetCategory: 'Plakat',
    ),
    _PromoSlide(
      title: 'Fresh Halfmoon\nDrops Today!',
      subtitle: '100% Live Arrival Guarantee.',
      ctaLabel: 'Explore Now',
      imagePath: 'assets/img/halfmoon super red.jpg',
      targetCategory: 'Halfmoon',
    ),
    _PromoSlide(
      title: 'Contest Grade\nKoi Collection',
      subtitle: 'Direct from Jogja breeders.',
      ctaLabel: 'Shop Koi',
      imagePath: 'assets/img/koi.jpg',
      targetCategory: 'Koi',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _favoritesManager.addListener(_refresh);
    _cartManager.addListener(_refresh);
    _userSession.addListener(_refresh);
  }

  @override
  void dispose() {
    _favoritesManager.removeListener(_refresh);
    _cartManager.removeListener(_refresh);
    _userSession.removeListener(_refresh);
    _searchController.dispose();
    _bannerController.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  List<Fish> get _visibleFish {
    if (_selectedCategory == 'All') return fishList;
    return fishList
        .where(
          (f) => f.category.toUpperCase() == _selectedCategory.toUpperCase(),
        )
        .toList();
  }

  void _openDetail(Fish fish) {
    Navigator.push(
      context,
      cupanginPageRoute<void>(DetailScreen(fish: fish)),
    );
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

  void _openQuickFilterMenu(BuildContext anchorContext) {
    showCupanginAnchoredMenu(
      anchorContext: anchorContext,
      title: 'Filter by Morph',
      options: _homeCategories.map((cat) {
        return CupanginMenuOption(
          label: cat.label,
          icon: cat.icon,
          selected: _selectedCategory == cat.filterKey,
          onTap: () {
            setState(() => _selectedCategory = cat.filterKey);
            widget.onOpenCatalog?.call(cat.filterKey);
          },
        );
      }).toList(),
    );
  }

  void _openBagMenu(BuildContext anchorContext) {
    final count = _cartManager.items.fold<int>(0, (s, e) => s + e.quantity);
    showCupanginAnchoredMenu(
      anchorContext: anchorContext,
      title: 'Your Cart ($count)',
      options: [
        CupanginMenuOption(
          label: 'Open Orders & Cart',
          subtitle: formatRupiah(_cartManager.total),
          icon: Icons.shopping_bag_outlined,
          selected: true,
          onTap: () => widget.onOpenOrders?.call(),
        ),
        CupanginMenuOption(
          label: 'Browse All Bettas',
          subtitle: '${fishList.length} available',
          icon: Icons.grid_view_rounded,
          onTap: () => widget.onOpenCatalog?.call('All'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final featured = _visibleFish.isNotEmpty ? _visibleFish : fishList;
    final textScale = cupanginTextScale(context);
    final cardExtent = cupanginProductCardExtent(context);
    final bannerHeight = (164 + (textScale - 1.0) * 110).clamp(164.0, 290.0);
    final chipRowHeight = (42 + (textScale - 1.0) * 18).clamp(42.0, 64.0);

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
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                child: Row(
                  children: [
                    Semantics(
                      button: true,
                      label: 'Open profile',
                      child: GestureDetector(
                        onTap: widget.onOpenProfile,
                        child: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                            image: const DecorationImage(
                              image: AssetImage('assets/img/login.jpg'),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: widget.onOpenProfile,
                        behavior: HitTestBehavior.opaque,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Welcome Back',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: CupanginColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    _userSession.displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily:
                                          CupanginTheme.displayFontFamily,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: CupanginColors.textPrimary,
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                const Icon(
                                  Icons.verified_rounded,
                                  size: 16,
                                  color: CupanginColors.brandBlue,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Builder(
                      builder: (bagCtx) => CupanginCircleIconButton(
                        icon: Icons.shopping_bag_outlined,
                        semanticLabel: 'Open orders bag',
                        showBadgeDot: _cartManager.items.isNotEmpty,
                        onTap: () => _openBagMenu(bagCtx),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(
                              CupanginRadius.pill,
                            ),
                            border: Border.all(
                              color: CupanginColors.controlBorder,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: TextField(
                          controller: _searchController,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (value) {
                            widget.onOpenCatalog?.call(
                              _selectedCategory,
                              query: value.trim(),
                            );
                          },
                          decoration: InputDecoration(
                            hintText: "What's on your list?",
                            hintStyle: const TextStyle(
                              color: CupanginColors.textMuted,
                              fontSize: 14,
                            ),
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: CupanginColors.textSecondary,
                              size: 21,
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 13,
                            ),
                          ),
                        ),
                      ),
                    ),
                    ),
                    const SizedBox(width: 10),
                    Builder(
                      builder: (filterCtx) => CupanginCircleIconButton(
                        icon: Icons.tune_rounded,
                        size: 48,
                        semanticLabel: 'Filter bettas',
                        onTap: () => _openQuickFilterMenu(filterCtx),
                      ),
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
                  itemCount: _homeCategories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = _homeCategories[index];
                    final selected = _selectedCategory == cat.filterKey;

                    return CupanginStaggeredItem(
                      index: index,
                      beginOffset: const Offset(0.08, 0),
                      child: Semantics(
                        button: true,
                        selected: selected,
                        label: cat.label,
                        child: CupanginPressable(
                          onTap: () {
                            setState(() => _selectedCategory = cat.filterKey);
                            if (cat.filterKey != 'All') {
                              widget.onOpenCatalog?.call(cat.filterKey);
                            }
                          },
                          child: AnimatedContainer(
                            duration: CupanginMotion.fast,
                            curve: CupanginMotion.easeOut,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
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
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  cat.icon,
                                  size: 16,
                                  color: selected
                                      ? Colors.white
                                      : CupanginColors.textSecondary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  cat.label,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? Colors.white
                                        : CupanginColors.textPrimary,
                                  ),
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
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            SliverToBoxAdapter(
              child: Column(
                children: [
                  SizedBox(
                    height: bannerHeight,
                    child: PageView.builder(
                      controller: _bannerController,
                      itemCount: _promoSlides.length,
                      onPageChanged: (idx) {
                        setState(() => _bannerIndex = idx);
                      },
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: _buildPromoBanner(_promoSlides[index]),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_promoSlides.length, (index) {
                      final active = index == _bannerIndex;
                      return AnimatedContainer(
                        duration: CupanginMotion.fast,
                        curve: CupanginMotion.easeOut,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: active ? 18 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: active
                              ? CupanginColors.brandBlue
                              : CupanginColors.border,
                          borderRadius: BorderRadius.circular(
                            CupanginRadius.pill,
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Featured Products',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: CupanginTheme.displayFontFamily,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: CupanginColors.textPrimary,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () =>
                          widget.onOpenCatalog?.call(_selectedCategory),
                      style: TextButton.styleFrom(
                        foregroundColor: CupanginColors.brandBlue,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: const Text(
                        'See All',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: SizedBox(
                height: cardExtent,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: featured.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final fish = featured[index];
                    return CupanginStaggeredItem(
                      index: index,
                      beginOffset: const Offset(0.06, 0),
                      child: SizedBox(
                        width: 170,
                        child: CupanginEcomProductCard(
                          fish: fish,
                          isFavorite: _favoritesManager.isFavorite(fish),
                          onTap: () => _openDetail(fish),
                          onToggleFavorite: () => _toggleFavorite(fish),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Popular Bettas',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: CupanginTheme.displayFontFamily,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: CupanginColors.textPrimary,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${fishList.length} available',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: CupanginColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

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
                    final fish = fishList[index];
                    return CupanginStaggeredItem(
                      index: index,
                      child: CupanginEcomProductCard(
                        fish: fish,
                        isFavorite: _favoritesManager.isFavorite(fish),
                        onTap: () => _openDetail(fish),
                        onToggleFavorite: () => _toggleFavorite(fish),
                      ),
                    );
                  },
                  childCount: fishList.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPromoBanner(_PromoSlide slide) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            CupanginColors.promoBlueStart,
            CupanginColors.promoBlueEnd,
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: CupanginColors.brandBlue.withValues(alpha: 0.24),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -28,
            top: -28,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.12),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        slide.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: CupanginTheme.displayFontFamily,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -0.3,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        slide.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: CupanginColors.promoOnBlueMuted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      CupanginPressable(
                        onTap: () =>
                            widget.onOpenCatalog?.call(slide.targetCategory),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: CupanginColors.promoYellow,
                            borderRadius: BorderRadius.circular(
                              CupanginRadius.pill,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.shopping_bag_outlined,
                                size: 15,
                                color: CupanginColors.textPrimary,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  slide.ctaLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: CupanginColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 4,
                  child: AspectRatio(
                    aspectRatio: 0.95,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset(
                          slide.imagePath,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}