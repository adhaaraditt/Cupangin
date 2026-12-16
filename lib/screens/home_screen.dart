import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../data/favorites_manager.dart';
import '../data/fish_data.dart';
import '../data/user_session.dart';
import '../theme/cupangin_theme.dart';
import '../widgets/cupangin_headers.dart';
import '../widgets/cupangin_popups.dart';
import '../widgets/cupangin_widgets.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool showInitialSkeleton;
  final ValueChanged<String>? onCategorySelected;
  final VoidCallback? onOpenSaved;
  final VoidCallback? onOpenOrders;
  final VoidCallback? onOpenProfile;

  const HomeScreen({
    super.key,
    this.showInitialSkeleton = false,
    this.onCategorySelected,
    this.onOpenSaved,
    this.onOpenOrders,
    this.onOpenProfile,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FavoritesManager _favoritesManager = FavoritesManager();
  final UserSession _userSession = UserSession();
  final ScrollController _scrollController = ScrollController();

  late bool _isLoadingSkeleton;
  bool _showKeepGoingPill = true;
  Timer? _skeletonTimer;

  @override
  void initState() {
    super.initState();
    _isLoadingSkeleton = widget.showInitialSkeleton;
    _favoritesManager.addListener(_onStateChanged);
    _userSession.addListener(_onStateChanged);
    _scrollController.addListener(_onScroll);

    if (_isLoadingSkeleton) {
      _skeletonTimer = Timer(const Duration(milliseconds: 620), () {
        if (mounted) {
          setState(() => _isLoadingSkeleton = false);
        }
      });
    }
  }

  @override
  void dispose() {
    _skeletonTimer?.cancel();
    _favoritesManager.removeListener(_onStateChanged);
    _userSession.removeListener(_onStateChanged);
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  void _onScroll() {
    final shouldShow = _scrollController.offset < 140;
    if (shouldShow != _showKeepGoingPill && mounted) {
      setState(() => _showKeepGoingPill = shouldShow);
    }
  }

  void _toggleFavoriteWithPopup(Fish fish) {
    final willBeFav = !_favoritesManager.isFavorite(fish);
    _favoritesManager.toggleFavorite(fish);
    showCupanginToastPopup(
      context,
      message: willBeFav
          ? 'Saved ${fish.name}'
          : 'Removed ${fish.name} from Saved',
      icon: willBeFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
      iconColor: willBeFav
          ? CupanginColors.brandBlue
          : CupanginColors.textOnDarkMuted,
    );
  }

  void _openNotificationsPopup() {
    showCupanginSheetPopup<void>(
      context: context,
      title: 'Notifications',
      subtitle: 'Live updates from your Cupangin orders & breeders',
      builder: (sheetContext) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildNotificationTile(
            icon: Icons.local_shipping_rounded,
            tint: CupanginColors.brandBlueTint,
            iconColor: CupanginColors.brandBlue,
            title: 'Oxygenated & ready for pickup',
            body: 'Samudra Betta packed your Blue Rim Plakat for express courier.',
            time: '12m ago',
          ),
          const SizedBox(height: 10),
          _buildNotificationTile(
            icon: Icons.local_offer_rounded,
            tint: CupanginColors.aquaTealTint,
            iconColor: CupanginColors.aquaTeal,
            title: 'Price drop on Koi Nemo',
            body: 'Save Rp 50rb today from Jogja Koi Betta.',
            time: '2h ago',
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              Navigator.of(sheetContext).pop();
              widget.onOpenOrders?.call();
            },
            child: const Text('Track My Orders'),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationTile({
    required IconData icon,
    required Color tint,
    required Color iconColor,
    required String title,
    required String body,
    required String time,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: CupanginColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(CupanginRadius.md),
        border: Border.all(color: CupanginColors.borderSubtle),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: CupanginColors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      time,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: CupanginColors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 13,
                    color: CupanginColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openTrackingPopup() {
    showCupanginPopup<void>(
      context: context,
      icon: Icons.local_shipping_rounded,
      title: 'Live Package Tracking',
      message:
          'Sync your email to track every Cupangin betta order automatically with live oxygen express updates.',
      primaryLabel: _userSession.trackingConnected
          ? 'View Active Orders'
          : 'Connect Now',
      secondaryLabel: 'Later',
      onPrimary: () {
        if (!_userSession.trackingConnected) {
          _userSession.setTrackingConnected(true);
          showCupanginToastPopup(
            context,
            message: 'Email tracking connected',
          );
        }
        widget.onOpenOrders?.call();
      },
    );
  }

  void _openBreederOptionsPopup(String storeName, String categoryTarget) {
    showCupanginSheetPopup<void>(
      context: context,
      title: storeName,
      subtitle: 'Verified Indonesian betta breeder',
      builder: (sheetContext) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.storefront_rounded),
            title: const Text(
              'Browse all bettas from this farm',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            onTap: () {
              Navigator.of(sheetContext).pop();
              widget.onCategorySelected?.call(categoryTarget);
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.verified_rounded),
            title: const Text(
              'Follow breeder for drop alerts',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            onTap: () {
              Navigator.of(sheetContext).pop();
              showCupanginToastPopup(
                context,
                message: 'Following $storeName',
                icon: Icons.verified_rounded,
              );
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.ios_share_rounded),
            title: const Text(
              'Copy breeder store link',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            onTap: () {
              Navigator.of(sheetContext).pop();
              showCupanginToastPopup(
                context,
                message: 'Store link copied',
                icon: Icons.link_rounded,
              );
            },
          ),
        ],
      ),
    );
  }

  void _openDetail(Fish fish) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailScreen(fish: fish),
      ),
    );
  }

  void _scrollDownFeed() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      (_scrollController.offset + 380).clamp(
        0.0,
        _scrollController.position.maxScrollExtent,
      ),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CupanginColors.background,
      body: SafeArea(
        bottom: false,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          child: _isLoadingSkeleton
              ? _buildSkeletonPlaceholder()
              : _buildFeedContent(),
        ),
      ),
    );
  }

  Widget _buildSkeletonPlaceholder() {
    return Padding(
      key: const ValueKey('home_skeleton'),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _SkeletonBox(width: 44, height: 44, isCircle: true),
              const SizedBox(width: 8),
              _SkeletonBox(width: 44, height: 44, isCircle: true),
              const SizedBox(width: 8),
              Expanded(child: _SkeletonBox(height: 44, radius: 999)),
              const SizedBox(width: 8),
              Expanded(child: _SkeletonBox(height: 44, radius: 999)),
              const SizedBox(width: 8),
              Expanded(child: _SkeletonBox(height: 44, radius: 999)),
            ],
          ),
          const SizedBox(height: 16),
          _SkeletonBox(height: 68, radius: 22),
          const SizedBox(height: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 100),
              child: _SkeletonBox(height: double.infinity, radius: 28),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedContent() {
    final samudraCollection = [fishList[0], fishList[3], fishList[2]];
    final koiCollection = [fishList[5], fishList[1], fishList[4]];

    return Stack(
      key: const ValueKey('home_content'),
      children: [
        CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverToBoxAdapter(
              child: CupanginHomeHeader(
                userName: _userSession.displayName,
                userInitial: _userSession.initial,
                onBrandTap: () {
                  showCupanginPopup<void>(
                    context: context,
                    icon: Icons.verified_user_rounded,
                    title: 'Cupangin Marketplace',
                    message:
                        'Every betta is sourced from verified Indonesian breeders with oxygenated express shipping and 100% Live Arrival Guarantee.',
                    primaryLabel: 'Explore Bettas',
                    secondaryLabel: 'Close',
                    onPrimary: () => widget.onCategorySelected?.call('All'),
                  );
                },
                onGridTap: () => widget.onCategorySelected?.call('All'),
                onNotificationTap: _openNotificationsPopup,
                onAvatarTap: () => widget.onOpenProfile?.call(),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      CupanginPillChip(
                        label: 'Deals',
                        icon: Icons.local_offer_rounded,
                        onTap: () => widget.onCategorySelected?.call('All'),
                      ),
                      const SizedBox(width: 8),
                      CupanginPillChip(
                        label: 'Following',
                        icon: Icons.verified_rounded,
                        showRedDot: true,
                        onTap: () => widget.onCategorySelected?.call('Plakat'),
                      ),
                      const SizedBox(width: 8),
                      CupanginPillChip(
                        label: 'Saved',
                        icon: Icons.favorite_rounded,
                        onTap: () => widget.onOpenSaved?.call(),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildTrackingBannerCard(),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildEditorialStoreCard(
                  storeName: 'SAMUDRA BETTA',
                  rating: '4.9',
                  reviews: '2.1K',
                  backdropImage: fishList[0].imagePath,
                  scrimColor: const Color(0xFF1F2B3D),
                  bottomCta: 'Shop all',
                  items: samudraCollection,
                  categoryTarget: 'Plakat',
                  showOriginalStrike: true,
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

             SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildEditorialStoreCard(
                  storeName: 'JOGJA KOI BETTA',
                  rating: '4.8',
                  reviews: '1.2K',
                  backdropImage: fishList[5].imagePath,
                  scrimColor: const Color(0xFF3E342D),
                  bottomCta: 'Save Rp 50rb',
                  items: koiCollection,
                  categoryTarget: 'Koi',
                  spacedBrandLetters: true,
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildRecentlyViewedDarkCard(),
              ),
            ),

            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(
                  top: 24,
                  bottom: CupanginSpacing.bottomNavClearance + 20,
                ),
                child: Column(
                  children: [
                    CupanginWordmark(
                      fontSize: 22,
                      color: CupanginColors.brandBlue,
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Curated Indonesian Betta Marketplace',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: CupanginColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        Positioned(
          left: 0,
          right: 0,
          bottom: 84,
          child: IgnorePointer(
            ignoring: !_showKeepGoingPill,
            child: AnimatedOpacity(
              opacity: _showKeepGoingPill ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 220),
              child: Center(
                child: Material(
                  color: CupanginColors.brandBlue,
                  shape: const StadiumBorder(),
                  elevation: 8,
                  shadowColor: CupanginColors.brandBlue.withValues(alpha: 0.35),
                  child: InkWell(
                    onTap: _scrollDownFeed,
                    customBorder: const StadiumBorder(),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Keep going',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.1,
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(
                            Icons.arrow_downward_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTrackingBannerCard() {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: _openTrackingPopup,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: CupanginColors.border, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.045),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const CupanginParcelGraphic(size: 42),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Connect email to see more deliveries',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: CupanginColors.textPrimary,
                        letterSpacing: -0.2,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Track more of your packages with Cupangin',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: CupanginColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: CupanginColors.textPrimary,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }

   Widget _buildEditorialStoreCard({
    required String storeName,
    required String rating,
    required String reviews,
    required String backdropImage,
    required Color scrimColor,
    required String bottomCta,
    required List<Fish> items,
    required String categoryTarget,
    bool showOriginalStrike = false,
    bool spacedBrandLetters = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: scrimColor,
        borderRadius: BorderRadius.circular(CupanginRadius.xl),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Image.asset(
                backdropImage,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    scrimColor.withValues(alpha: 0.72),
                    scrimColor.withValues(alpha: 0.86),
                    scrimColor.withValues(alpha: 0.94),
                  ],
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 12, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        storeName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: CupanginTheme.displayFontFamily,
                          fontSize: spacedBrandLetters ? 15 : 17,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: spacedBrandLetters ? 1.8 : -0.4,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          rating,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.star_rounded,
                          size: 13,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '($reviews)',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () =>
                          _openBreederOptionsPopup(storeName, categoryTarget),
                      tooltip: 'More from $storeName',
                      icon: const Icon(
                        Icons.more_horiz_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(
                height: 176,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final fish = items[index];
                    final isFav = _favoritesManager.isFavorite(fish);
                    final showStrike = showOriginalStrike && index == 0;
                    final originalPrice = fish.price + 75000;

                    return GestureDetector(
                      onTap: () => _openDetail(fish),
                      child: Container(
                        width: 158,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              fish.imagePath,
                              fit: BoxFit.cover,
                            ),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.black.withValues(alpha: 0.22),
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.26),
                                  ],
                                  stops: const [0.0, 0.45, 1.0],
                                ),
                              ),
                            ),
                            Positioned(
                              top: 10,
                              left: 10,
                              right: 10,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.56),
                                    borderRadius: BorderRadius.circular(
                                      CupanginRadius.pill,
                                    ),
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          formatCompactRupiah(fish.price),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        if (showStrike) ...[
                                          const SizedBox(width: 5),
                                          Text(
                                            formatCompactRupiah(originalPrice),
                                            style: TextStyle(
                                              color: Colors.white.withValues(
                                                alpha: 0.72,
                                              ),
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w500,
                                              decoration:
                                                  TextDecoration.lineThrough,
                                              decorationColor: Colors.white
                                                  .withValues(alpha: 0.72),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 6,
                              right: 6,
                              child: Semantics(
                                button: true,
                                label: isFav
                                    ? 'Remove ${fish.name} from saved'
                                    : 'Save ${fish.name}',
                                child: GestureDetector(
                                  onTap: () => _toggleFavoriteWithPopup(fish),
                                  behavior: HitTestBehavior.opaque,
                                  child: SizedBox(
                                    width: 44,
                                    height: 44,
                                    child: Center(
                                      child: AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 180,
                                        ),
                                        width: 34,
                                        height: 34,
                                        decoration: BoxDecoration(
                                          color: isFav
                                              ? CupanginColors.brandBlue
                                              : Colors.black.withValues(
                                                  alpha: 0.44,
                                                ),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          isFav
                                              ? Icons.favorite_rounded
                                              : Icons.favorite_border_rounded,
                                          color: Colors.white,
                                          size: 17,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        bottomCta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: CupanginTheme.displayFontFamily,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Semantics(
                      button: true,
                      label: 'Explore $storeName',
                      child: Material(
                        color: Colors.white.withValues(alpha: 0.18),
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: () =>
                              widget.onCategorySelected?.call(categoryTarget),
                          customBorder: const CircleBorder(),
                          child: const SizedBox(
                            width: 44,
                            height: 44,
                            child: Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 20,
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
        ],
      ),
    );
  }

  Widget _buildRecentlyViewedDarkCard() {
    return Container(
      decoration: BoxDecoration(
        color: CupanginColors.obsidian,
        borderRadius: BorderRadius.circular(CupanginRadius.xl),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Text(
              'Jump back in',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: CupanginColors.textOnDarkMuted,
                letterSpacing: -0.1,
              ),
            ),
          ),
          SizedBox(
            height: 174,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: fishList.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final fish = fishList[index];
                final isFav = _favoritesManager.isFavorite(fish);
                final hasPromo = fish.discountLabel != null;

                return GestureDetector(
                  onTap: () => _openDetail(fish),
                  child: Container(
                    width: 158,
                    decoration: BoxDecoration(
                      color: CupanginColors.obsidianElevated,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          fish.imagePath,
                          fit: BoxFit.cover,
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.25),
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.30),
                              ],
                              stops: const [0.0, 0.45, 1.0],
                            ),
                          ),
                        ),
                        Positioned(
                          top: 10,
                          left: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: hasPromo
                                  ? CupanginColors.brandBlue
                                  : Colors.black.withValues(alpha: 0.54),
                              borderRadius: BorderRadius.circular(
                                CupanginRadius.pill,
                              ),
                            ),
                            child: Text(
                              hasPromo
                                  ? fish.discountLabel!
                                  : formatCompactRupiah(fish.price),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.1,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 6,
                          right: 6,
                          child: Semantics(
                            button: true,
                            label: isFav
                                ? 'Remove ${fish.name} from saved'
                                : 'Save ${fish.name}',
                            child: GestureDetector(
                              onTap: () =>
                                  _favoritesManager.toggleFavorite(fish),
                              behavior: HitTestBehavior.opaque,
                              child: SizedBox(
                                width: 44,
                                height: 44,
                                child: Center(
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: isFav
                                          ? CupanginColors.brandBlue
                                          : Colors.black.withValues(
                                              alpha: 0.46,
                                            ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      isFav
                                          ? Icons.favorite_rounded
                                          : Icons.favorite_border_rounded,
                                      color: Colors.white,
                                      size: 17,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Expanded(
                  child: Text(
                    'Recently viewed',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: CupanginTheme.displayFontFamily,
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Semantics(
                  button: true,
                  label: 'Browse all fish',
                  child: Material(
                    color: CupanginColors.obsidianElevated,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: () => widget.onCategorySelected?.call('All'),
                      customBorder: const CircleBorder(),
                      child: const SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 20,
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

class _SkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;
  final bool isCircle;

  const _SkeletonBox({
    this.width,
    required this.height,
    this.radius = 16,
    this.isCircle = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: CupanginColors.surfaceSoft,
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : BorderRadius.circular(radius),
      ),
    );
  }
}