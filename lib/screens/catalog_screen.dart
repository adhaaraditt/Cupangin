import 'package:flutter/material.dart';
import '../data/cart_manager.dart';
import '../data/favorites_manager.dart';
import '../data/fish_data.dart';
import '../theme/cupangin_theme.dart';
import '../widgets/cupangin_motion.dart';
import '../widgets/cupangin_popups.dart';
import '../widgets/cupangin_widgets.dart';
import 'detail_screen.dart';

class _VisualCategory {
  final String label;
  final String filterKey;
  final String imagePath;

  const _VisualCategory(this.label, this.filterKey, this.imagePath);
}

class CatalogScreen extends StatefulWidget {
  final String initialCategory;
  final String initialQuery;
  final VoidCallback? onOpenCart;

  const CatalogScreen({
    super.key,
    this.initialCategory = 'All',
    this.initialQuery = '',
    this.onOpenCart,
  });

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final FavoritesManager _favoritesManager = FavoritesManager();
  final CartManager _cartManager = CartManager();
  late final TextEditingController _searchController;

  late String _selectedCategory;
  String _searchQuery = '';
  String _sortBy = 'Recommended';
  double? _minRating;
  String? _selectedSize;
  String? _selectedGrade;

  static const List<_VisualCategory> _visualCategories = [
    _VisualCategory('All', 'All', 'assets/img/blue rim plakat.jpg'),
    _VisualCategory('Plakat', 'Plakat', 'assets/img/halfmoon multi color.jpg'),
    _VisualCategory('Halfmoon', 'Halfmoon', 'assets/img/halfmoon super red.jpg'),
    _VisualCategory(
      'Crowntail',
      'Crowntail',
      'assets/img/black orchid crowntail.jpg',
    ),
    _VisualCategory(
      'Dumbo Ear',
      'Dumbo Ear',
      'assets/img/dumbo ear halfmoon.jpg',
    ),
    _VisualCategory('Koi', 'Koi', 'assets/img/koi.jpg'),
  ];

  @override
  void initState() {
    super.initState();
    _selectedCategory = _normalizeCategory(widget.initialCategory);
    _searchQuery = widget.initialQuery;
    _searchController = TextEditingController(text: widget.initialQuery);
    _favoritesManager.addListener(_refresh);
    _cartManager.addListener(_refresh);
  }

  @override
  void dispose() {
    _favoritesManager.removeListener(_refresh);
    _cartManager.removeListener(_refresh);
    _searchController.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  String _normalizeCategory(String raw) {
    for (final cat in _visualCategories) {
      if (cat.filterKey.toUpperCase() == raw.toUpperCase()) {
        return cat.filterKey;
      }
    }
    return 'All';
  }

  List<Fish> get _filteredFish {
    List<Fish> result = List<Fish>.from(fishList);

    if (_selectedCategory != 'All') {
      result = result
          .where(
            (f) => f.category.toUpperCase() == _selectedCategory.toUpperCase(),
          )
          .toList();
    }

    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.trim().toLowerCase();
      result = result.where((f) {
        return f.name.toLowerCase().contains(q) ||
            f.category.toLowerCase().contains(q) ||
            f.sellerName.toLowerCase().contains(q) ||
            f.location.toLowerCase().contains(q);
      }).toList();
    }

    if (_minRating != null) {
      result = result.where((f) => f.sellerRating >= _minRating!).toList();
    }
    if (_selectedSize != null) {
      result = result.where((f) => f.size == _selectedSize).toList();
    }
    if (_selectedGrade != null) {
      result = result.where((f) => f.grade == _selectedGrade).toList();
    }

    switch (_sortBy) {
      case 'Price: Low to High':
        result.sort((a, b) => a.price.compareTo(b.price));
      case 'Price: High to Low':
        result.sort((a, b) => b.price.compareTo(a.price));
      case 'Top Rated':
        result.sort((a, b) => b.sellerRating.compareTo(a.sellerRating));
    }

    return result;
  }

  void _openCategoryMenu(BuildContext anchorContext) {
    showCupanginAnchoredMenu(
      anchorContext: anchorContext,
      title: 'Category',
      options: _visualCategories.map((cat) {
        return CupanginMenuOption(
          label: cat.label,
          icon: Icons.water_drop_outlined,
          selected: _selectedCategory == cat.filterKey,
          onTap: () => setState(() => _selectedCategory = cat.filterKey),
        );
      }).toList(),
    );
  }

  void _openSortMenu(BuildContext anchorContext) {
    const options = [
      'Recommended',
      'Price: Low to High',
      'Price: High to Low',
      'Top Rated',
    ];
    showCupanginAnchoredMenu(
      anchorContext: anchorContext,
      title: 'Sort Bettas',
      options: options.map((option) {
        return CupanginMenuOption(
          label: option,
          icon: Icons.sort_rounded,
          selected: _sortBy == option,
          onTap: () {
            setState(() => _sortBy = option);
            showCupanginToastPopup(
              context,
              message: 'Sorted by $option',
              icon: Icons.tune_rounded,
            );
          },
        );
      }).toList(),
    );
  }

  void _openOptionMenu({
    required BuildContext anchorContext,
    required String title,
    required List<String> options,
    required String? current,
    required ValueChanged<String?> onSelected,
  }) {
    showCupanginAnchoredMenu(
      anchorContext: anchorContext,
      title: title,
      width: 210,
      options: [
        CupanginMenuOption(
          label: 'Any',
          icon: Icons.all_inclusive_rounded,
          selected: current == null,
          onTap: () => onSelected(null),
        ),
        ...options.map(
          (opt) => CupanginMenuOption(
            label: opt,
            icon: Icons.check_circle_outline_rounded,
            selected: current == opt,
            onTap: () => onSelected(opt),
          ),
        ),
      ],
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

  @override
  Widget build(BuildContext context) {
    final items = _filteredFish;
    final cartItemsCount = _cartManager.items.fold<int>(
      0,
      (sum, item) => sum + item.quantity,
    );
    final textScale = cupanginTextScale(context);
    final filterRowHeight = (36 + (textScale - 1.0) * 18).clamp(36.0, 58.0);
    final visualCatHeight = (92 + (textScale - 1.0) * 24).clamp(92.0, 124.0);
    final cardExtent = cupanginProductCardExtent(context);

    return Scaffold(
      backgroundColor: CupanginColors.pageBg,
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: Row(
                      children: [
                        CupanginCircleIconButton(
                          icon: Icons.arrow_back_rounded,
                          semanticLabel: 'Go back',
                          onTap: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 46),
                            padding: const EdgeInsets.only(right: 6),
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
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _searchController,
                                    onChanged: (v) =>
                                        setState(() => _searchQuery = v),
                                    textInputAction: TextInputAction.search,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w500,
                                      color: CupanginColors.textPrimary,
                                    ),
                                    decoration: const InputDecoration(
                                      hintText: 'Search bettas...',
                                      hintStyle: TextStyle(
                                        color: CupanginColors.textMuted,
                                        fontSize: 13.5,
                                      ),
                                      prefixIcon: Icon(
                                        Icons.search_rounded,
                                        size: 20,
                                        color: CupanginColors.textSecondary,
                                      ),
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      filled: false,
                                      contentPadding: EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                    ),
                                  ),
                                ),
                                Builder(
                                  builder: (catCtx) => CupanginPressable(
                                    onTap: () => _openCategoryMenu(catCtx),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: CupanginColors.brandBlueTint,
                                        borderRadius: BorderRadius.circular(
                                          CupanginRadius.pill,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.water_drop_rounded,
                                            size: 14,
                                            color: CupanginColors.brandBlue,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            _selectedCategory,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: CupanginColors.brandBlue,
                                            ),
                                          ),
                                          const Icon(
                                            Icons.keyboard_arrow_down_rounded,
                                            size: 16,
                                            color: CupanginColors.brandBlue,
                                          ),
                                        ],
                                      ),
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
                ),

                SliverToBoxAdapter(
                  child: SizedBox(
                    height: filterRowHeight,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        Builder(
                          builder: (sortCtx) => _CompactFilterChip(
                            label: 'Filter',
                            leadingIcon: Icons.tune_rounded,
                            active: _sortBy != 'Recommended',
                            onTap: () => _openSortMenu(sortCtx),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _CompactFilterChip(
                          label: _minRating != null
                              ? '${_minRating!}+ ★'
                              : 'Rating',
                          showChevron: true,
                          active: _minRating != null,
                          onTap: () {
                            setState(() {
                              _minRating = _minRating == null ? 4.8 : null;
                            });
                            showCupanginToastPopup(
                              context,
                              message: _minRating != null
                                  ? 'Showing 4.8★+ breeders'
                                  : 'Rating filter cleared',
                              icon: Icons.star_rounded,
                              iconColor: CupanginColors.starGold,
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                        Builder(
                          builder: (sizeCtx) => _CompactFilterChip(
                            label: _selectedSize != null
                                ? 'Size $_selectedSize'
                                : 'Size',
                            showChevron: true,
                            active: _selectedSize != null,
                            onTap: () => _openOptionMenu(
                              anchorContext: sizeCtx,
                              title: 'Betta Size',
                              options: const ['L', 'M+', 'M'],
                              current: _selectedSize,
                              onSelected: (val) =>
                                  setState(() => _selectedSize = val),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Builder(
                          builder: (gradeCtx) => _CompactFilterChip(
                            label: _selectedGrade ?? 'Grade',
                            showChevron: true,
                            active: _selectedGrade != null,
                            onTap: () => _openOptionMenu(
                              anchorContext: gradeCtx,
                              title: 'Contest Grade',
                              options: const [
                                'Grade A++',
                                'Grade A+',
                                'Grade A',
                              ],
                              current: _selectedGrade,
                              onSelected: (val) =>
                                  setState(() => _selectedGrade = val),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 14)),

                SliverToBoxAdapter(
                  child: SizedBox(
                    height: visualCatHeight,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _visualCategories.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final cat = _visualCategories[index];
                        final selected = _selectedCategory == cat.filterKey;

                        return CupanginStaggeredItem(
                          index: index,
                          beginOffset: const Offset(0.08, 0),
                          child: Semantics(
                            button: true,
                            selected: selected,
                            label: cat.label,
                            child: CupanginPressable(
                              onTap: () => setState(
                                () => _selectedCategory = cat.filterKey,
                              ),
                              child: AnimatedContainer(
                                duration: CupanginMotion.fast,
                                curve: CupanginMotion.easeOut,
                                width: 74,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? CupanginColors.brandBlue
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: selected
                                        ? CupanginColors.brandBlue
                                        : CupanginColors.controlBorder,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      padding: const EdgeInsets.all(2.5),
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                      child: ClipOval(
                                        child: Image.asset(
                                          cat.imagePath,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      cat.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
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

                if (items.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 32, 24, 120),
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: CupanginColors.borderSubtle),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.search_off_rounded,
                              size: 38,
                              color: CupanginColors.textMuted,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'No matching bettas',
                              style: TextStyle(
                                fontFamily: CupanginTheme.displayFontFamily,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: CupanginColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Try clearing one of your filters to see all available bettas.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13.5,
                                color: CupanginColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _selectedCategory = 'All';
                                  _searchQuery = '';
                                  _minRating = null;
                                  _selectedSize = null;
                                  _selectedGrade = null;
                                });
                              },
                              child: const Text('Reset Filters'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      0,
                      16,
                      cartItemsCount > 0 ? 96 : 24,
                    ),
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

          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: CupanginFloatingCartBar(
              itemCount: cartItemsCount,
              totalAmount: _cartManager.total,
              onTap: () {
                if (widget.onOpenCart != null) {
                  widget.onOpenCart!();
                } else {
                  Navigator.pop(context);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactFilterChip extends StatelessWidget {
  final String label;
  final IconData? leadingIcon;
  final bool showChevron;
  final bool active;
  final VoidCallback onTap;

  const _CompactFilterChip({
    required this.label,
    required this.onTap,
    this.leadingIcon,
    this.showChevron = false,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return CupanginPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: CupanginMotion.fast,
        curve: CupanginMotion.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: active ? CupanginColors.brandBlueTint : Colors.white,
          borderRadius: BorderRadius.circular(CupanginRadius.pill),
          border: Border.all(
            color: active
                ? CupanginColors.brandBlue
                : CupanginColors.controlBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leadingIcon != null) ...[
              Icon(
                leadingIcon,
                size: 14,
                color: active
                    ? CupanginColors.brandBlue
                    : CupanginColors.textSecondary,
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: active
                    ? CupanginColors.brandBlue
                    : CupanginColors.textPrimary,
              ),
            ),
            if (showChevron) ...[
              const SizedBox(width: 2),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 16,
                color: active
                    ? CupanginColors.brandBlue
                    : CupanginColors.textSecondary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}