import 'package:flutter/material.dart';
import '../data/favorites_manager.dart';
import '../data/fish_data.dart';
import '../theme/cupangin_theme.dart';
import '../widgets/cupangin_headers.dart';
import '../widgets/cupangin_popups.dart';
import '../widgets/cupangin_widgets.dart';
import 'detail_screen.dart';

class CatalogScreen extends StatefulWidget {
  final String initialFilter;
  final ValueChanged<String>? onFilterChanged;
  final VoidCallback? onOpenProfile;

  const CatalogScreen({
    super.key,
    this.initialFilter = 'All',
    this.onFilterChanged,
    this.onOpenProfile,
  });

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late String _selectedFilter;
  String _searchQuery = '';
  String _sortBy = 'Recommended';
  bool _showSearchBar = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final FavoritesManager _favoritesManager = FavoritesManager();

  final List<String> _filters = [
    'All',
    'Plakat',
    'Halfmoon',
    'Crowntail',
    'Dumbo Ear',
    'Koi',
    'Others',
  ];

  @override
  void initState() {
    super.initState();
    _selectedFilter = _normalizeFilter(widget.initialFilter);
    _favoritesManager.addListener(_onFavoritesChanged);
  }

  @override
  void didUpdateWidget(CatalogScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialFilter != oldWidget.initialFilter) {
      _selectedFilter = _normalizeFilter(widget.initialFilter);
    }
  }

  @override
  void dispose() {
    _favoritesManager.removeListener(_onFavoritesChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onFavoritesChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  String _normalizeFilter(String raw) {
    for (final f in _filters) {
      if (f.toUpperCase() == raw.toUpperCase()) return f;
    }
    return 'All';
  }

  List<Fish> get _filteredFish {
    List<Fish> result = List<Fish>.from(fishList);

    if (_selectedFilter != 'All') {
      if (_selectedFilter.toUpperCase() == 'OTHERS') {
        const mainCategories = ['PLAKAT', 'HALFMOON', 'CROWNTAIL'];
        result = result
            .where((f) => !mainCategories.contains(f.category.toUpperCase()))
            .toList();
      } else {
        result = result
            .where(
              (f) => f.category.toUpperCase() == _selectedFilter.toUpperCase(),
            )
            .toList();
      }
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

  void _openSortSheet() {
    const options = [
      'Recommended',
      'Price: Low to High',
      'Price: High to Low',
      'Top Rated',
    ];
    showCupanginSheetPopup<void>(
      context: context,
      title: 'Sort bettas',
      subtitle: 'Choose how to order the catalog',
      builder: (sheetContext) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...options.map((option) {
              final selected = _sortBy == option;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  option,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? CupanginColors.brandBlue
                        : CupanginColors.textPrimary,
                  ),
                ),
                trailing: selected
                    ? const Icon(
                        Icons.check_circle_rounded,
                        color: CupanginColors.brandBlue,
                      )
                    : null,
                onTap: () {
                  setState(() => _sortBy = option);
                  Navigator.pop(sheetContext);
                  showCupanginToastPopup(
                    context,
                    message: 'Sorted by $option',
                    icon: Icons.tune_rounded,
                  );
                },
              );
            }),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredFish;

    return Scaffold(
      backgroundColor: CupanginColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverToBoxAdapter(
            child: CupanginSectionHeader(
              title: 'Explore',
              subtitle: '${fishList.length} verified bettas ready to ship',
              secondaryActionIcon: _showSearchBar
                  ? Icons.close_rounded
                  : Icons.search_rounded,
              secondaryActionLabel: _showSearchBar
                  ? 'Close search'
                  : 'Toggle search',
              onSecondaryAction: () {
                setState(() {
                  _showSearchBar = !_showSearchBar;
                  if (!_showSearchBar) {
                    _searchController.clear();
                    _searchQuery = '';
                    _searchFocusNode.unfocus();
                  }
                });
                if (_showSearchBar) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) _searchFocusNode.requestFocus();
                  });
                }
              },
              primaryActionIcon: Icons.tune_rounded,
              primaryActionLabel: 'Sort and filter',
              onPrimaryAction: _openSortSheet,
              bottomChild: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_showSearchBar) ...[
                    Container(
                      height: 46,
                      decoration: BoxDecoration(
                        color: CupanginColors.obsidianElevated,
                        borderRadius: BorderRadius.circular(
                          CupanginRadius.pill,
                        ),
                        border: Border.all(
                          color: CupanginColors.brandBlue,
                          width: 1.4,
                        ),
                      ),
                      child: TextField(
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        onChanged: (value) {
                          setState(() => _searchQuery = value);
                        },
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                        cursorColor: CupanginColors.brandBlue,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: 'Search bettas, breeders, grades...',
                          hintStyle: const TextStyle(
                            color: CupanginColors.textOnDarkMuted,
                            fontSize: 14,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  tooltip: 'Clear search',
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: CupanginColors.textOnDarkMuted,
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  CupanginFilterPillTray(
                    items: _filters,
                    selectedItem: _selectedFilter,
                    dark: true,
                    onSelected: (filter) {
                      setState(() => _selectedFilter = filter);
                      widget.onFilterChanged?.call(filter);
                    },
                  ),
                ],
              ),
            ),
          ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        '${items.length} ${items.length == 1 ? 'betta' : 'bettas'} found',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: CupanginColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _openSortSheet,
                      child: Row(
                        children: [
                          Text(
                            _sortBy,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: CupanginColors.brandBlue,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 18,
                            color: CupanginColors.brandBlue,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (items.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 120),
                  child: Column(
                    children: [
                      Container(
                        width: 68,
                        height: 68,
                        decoration: const BoxDecoration(
                          color: CupanginColors.surfaceSubtle,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.search_off_rounded,
                          size: 30,
                          color: CupanginColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'No matching bettas',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: CupanginColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Try a different search keyword or reset your category filter.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: CupanginColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 18),
                      OutlinedButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                            _selectedFilter = 'All';
                          });
                        },
                        child: const Text('Reset Filters'),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  0,
                  16,
                  CupanginSpacing.bottomNavClearance,
                ),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 18,
                    childAspectRatio: 0.56,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final fish = items[index];
                      return CupanginProductCard(
                        fish: fish,
                        isFavorite: _favoritesManager.isFavorite(fish),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DetailScreen(fish: fish),
                            ),
                          );
                        },
                        onToggleFavorite: () {
                          final willBeFav = !_favoritesManager.isFavorite(fish);
                          _favoritesManager.toggleFavorite(fish);
                          showCupanginToastPopup(
                            context,
                            message: willBeFav
                                ? 'Saved ${fish.name}'
                                : 'Removed ${fish.name} from Saved',
                            icon: willBeFav
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            iconColor: willBeFav
                                ? CupanginColors.brandBlue
                                : CupanginColors.textOnDarkMuted,
                          );
                        },
                      );
                    },
                    childCount: items.length,
                  ),
                ),
              ),
          ],
      ),
    );
  }
}