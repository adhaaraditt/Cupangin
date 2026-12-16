import 'package:flutter/material.dart';
import '../data/cart_manager.dart';
import '../data/favorites_manager.dart';
import '../data/fish_data.dart';
import '../theme/cupangin_theme.dart';
import '../widgets/cupangin_headers.dart';
import '../widgets/cupangin_popups.dart';
import '../widgets/cupangin_widgets.dart';
import 'detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  final bool showBackButton;
  final ValueChanged<int>? onNavigateTab;

  const FavoritesScreen({
    super.key,
    this.showBackButton = true,
    this.onNavigateTab,
  });

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final FavoritesManager _favoritesManager = FavoritesManager();
  String _savedFilter = 'All Saved';
  static const List<String> _savedFilters = ['All Saved', 'Deals', 'Grade A++'];

  @override
  void initState() {
    super.initState();
    _favoritesManager.addListener(_onFavoritesChanged);
  }

  @override
  void dispose() {
    _favoritesManager.removeListener(_onFavoritesChanged);
    super.dispose();
  }

  void _onFavoritesChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _openCollectionDetailPopup(
    FishCollection collection,
    List<Fish> favoriteFish,
  ) {
    final items = favoriteFish.isNotEmpty ? favoriteFish : fishList.take(3).toList();
    showCupanginSheetPopup<void>(
      context: context,
      title: collection.name,
      subtitle:
          '${collection.isPrivate ? 'Private collection' : 'Shared collection'} • ${items.length} bettas',
      builder: (sheetContext) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...items.take(4).map(
            (fish) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  fish.imagePath,
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                ),
              ),
              title: Text(
                fish.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
              subtitle: Text(
                formatRupiah(fish.price),
                style: const TextStyle(
                  color: CupanginColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.of(sheetContext).pop();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => DetailScreen(fish: fish)),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => Navigator.of(sheetContext).pop(),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  void _openCreateCollectionSheet() {
    final controller = TextEditingController();
    showCupanginSheetPopup<void>(
      context: context,
      title: 'Create collection',
      subtitle: 'Group your favorite bettas by morph, contest grade, or tank plan.',
      builder: (sheetContext) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: controller,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                hintText: 'e.g. Show Plakat, Koi Wishlist',
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                final text = controller.text.trim();
                if (text.isNotEmpty) {
                  _favoritesManager.addCollection(text);
                  Navigator.pop(sheetContext);
                  showCupanginToastPopup(
                    context,
                    message: 'Collection "$text" created',
                    icon: Icons.collections_bookmark_rounded,
                  );
                }
              },
              child: const Text('Save Collection'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final allFavorites = _favoritesManager.getFavoriteFish(fishList);
    final favoriteFish = switch (_savedFilter) {
      'Deals' => allFavorites.where((f) => f.discountLabel != null).toList(),
      'Grade A++' => allFavorites.where((f) => f.grade == 'Grade A++').toList(),
      _ => allFavorites,
    };
    final collections = _favoritesManager.collections;

    return Scaffold(
      backgroundColor: CupanginColors.background,
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              SliverToBoxAdapter(
                child: CupanginSectionHeader(
                  title: 'Saved',
                  subtitle:
                      '${allFavorites.length} bettas • ${collections.length} ${collections.length == 1 ? 'collection' : 'collections'}',
                  onBack: widget.showBackButton
                      ? () => Navigator.pop(context)
                      : null,
                  secondaryActionIcon: Icons.search_rounded,
                  secondaryActionLabel: 'Explore bettas',
                  onSecondaryAction: () {
                    if (widget.onNavigateTab != null) {
                      widget.onNavigateTab!(1);
                    } else if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    }
                  },
                  primaryActionIcon: Icons.add_rounded,
                  primaryActionLabel: 'Create collection',
                  onPrimaryAction: _openCreateCollectionSheet,
                  bottomChild: CupanginFilterPillTray(
                    items: _savedFilters,
                    selectedItem: _savedFilter,
                    dark: true,
                    onSelected: (value) {
                      setState(() => _savedFilter = value);
                    },
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 18)),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: Row(
                      children: [
                        const Text(
                          'Collections',
                          style: TextStyle(
                            fontFamily: CupanginTheme.displayFontFamily,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: CupanginColors.textPrimary,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 24,
                          height: 24,
                          decoration: const BoxDecoration(
                            color: CupanginColors.surfaceSubtle,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.chevron_right_rounded,
                            size: 17,
                            color: CupanginColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),


                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SizedBox(
                      height: 196,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: collections.length + 1,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final cardWidth =
                              (MediaQuery.of(context).size.width - 44) / 2;
                          if (index < collections.length) {
                            return SizedBox(
                              width: cardWidth.clamp(155.0, 220.0),
                              child: _buildFavsCollectionCard(
                                collections[index],
                                favoriteFish,
                              ),
                            );
                          }
                          return SizedBox(
                            width: cardWidth.clamp(155.0, 220.0),
                            child: _buildCreateCollectionCard(),
                          );
                        },
                      ),
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 22)),

                if (favoriteFish.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
                      child: Container(
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: CupanginColors.surfaceSubtle,
                          borderRadius: BorderRadius.circular(
                            CupanginRadius.xl,
                          ),
                          border: Border.all(color: CupanginColors.border),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 68,
                              height: 68,
                              decoration: const BoxDecoration(
                                color: CupanginColors.brandBlueTint,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.favorite_border_rounded,
                                size: 32,
                                color: CupanginColors.brandBlue,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'No saved bettas yet',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: CupanginColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Tap the heart icon on any betta fish to keep track of drops and price saves.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13.5,
                                color: CupanginColors.textSecondary,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton(
                              onPressed: () {
                                if (widget.onNavigateTab != null) {
                                  widget.onNavigateTab!(1);
                                } else if (Navigator.canPop(context)) {
                                  Navigator.pop(context);
                                }
                              },
                              child: const Text('Explore Bettas'),
                            ),
                          ],
                        ),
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
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 18,
                        childAspectRatio: 0.56,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final fish = favoriteFish[index];
                          return CupanginProductCard(
                            fish: fish,
                            isFavorite: _favoritesManager.isFavorite(fish),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      DetailScreen(fish: fish),
                                ),
                              );
                            },
                            onToggleFavorite: () {
                              final willBeFav =
                                  !_favoritesManager.isFavorite(fish);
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
                        childCount: favoriteFish.length,
                      ),
                    ),
                  ),
              ],
            ),

          if (widget.showBackButton)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: CupanginFloatingNavBar(
                currentIndex: 2,
                cartCount: CartManager().items.length,
                onTap: (index) {
                  if (index == 2) return;
                  if (widget.onNavigateTab != null) {
                    widget.onNavigateTab!(index);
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

  Widget _buildFavsCollectionCard(
    FishCollection collection,
    List<Fish> favoriteFish,
  ) {
    final previewImages = (favoriteFish.isNotEmpty ? favoriteFish : fishList)
        .take(3)
        .map((f) => f.imagePath)
        .toList();

    return Material(
      color: CupanginColors.surfaceSubtle,
      borderRadius: BorderRadius.circular(CupanginRadius.lg),
      child: InkWell(
        onTap: () => _openCollectionDetailPopup(collection, favoriteFish),
        borderRadius: BorderRadius.circular(CupanginRadius.lg),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(CupanginRadius.lg),
            border: Border.all(color: CupanginColors.border, width: 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
        children: [
          if (previewImages.isNotEmpty)
            Positioned(
              top: 14,
              left: 14,
              child: _MiniCollageTile(
                imagePath: previewImages[0],
                angle: -0.09,
                size: 52,
              ),
            ),
          if (previewImages.length > 1)
            Positioned(
              top: 10,
              right: 14,
              child: _MiniCollageTile(
                imagePath: previewImages[1],
                angle: 0.11,
                size: 50,
              ),
            ),
          if (previewImages.length > 2)
            Positioned(
              top: 56,
              left: 58,
              child: _MiniCollageTile(
                imagePath: previewImages[2],
                angle: 0.05,
                size: 54,
              ),
            ),
          Positioned(
            left: 14,
            right: 14,
            bottom: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (collection.isPrivate)
                  const Row(
                    children: [
                      Icon(
                        Icons.lock_rounded,
                        size: 13,
                        color: CupanginColors.textSecondary,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Private',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: CupanginColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 2),
                Text(
                  collection.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: CupanginTheme.displayFontFamily,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: CupanginColors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    ),
    );
  }

  Widget _buildCreateCollectionCard() {
    final stripImages = fishList.take(4).map((f) => f.imagePath).toList();
    return Material(
      color: CupanginColors.surfaceSubtle,
      borderRadius: BorderRadius.circular(CupanginRadius.lg),
      child: InkWell(
        onTap: _openCreateCollectionSheet,
        borderRadius: BorderRadius.circular(CupanginRadius.lg),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(CupanginRadius.lg),
            border: Border.all(color: CupanginColors.border, width: 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              const Center(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.add_rounded,
                        size: 24,
                        color: CupanginColors.textPrimary,
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Create collection',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: CupanginColors.textPrimary,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 8,
                right: 8,
                bottom: -8,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (int i = 0; i < stripImages.length; i++)
                      Transform.rotate(
                        angle: i.isEven ? -0.08 : 0.08,
                        child: Container(
                          width: 34,
                          height: 36,
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.asset(
                              stripImages[i],
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniCollageTile extends StatelessWidget {
  final String imagePath;
  final double angle;
  final double size;

  const _MiniCollageTile({
    required this.imagePath,
    required this.angle,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.09),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: Image.asset(imagePath, fit: BoxFit.cover),
        ),
      ),
    );
  }
}