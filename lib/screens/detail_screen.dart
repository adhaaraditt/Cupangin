import 'package:flutter/material.dart';
import '../data/cart_manager.dart';
import '../data/favorites_manager.dart';
import '../data/fish_data.dart';
import '../theme/cupangin_theme.dart';
import '../widgets/cupangin_headers.dart';
import '../widgets/cupangin_popups.dart';
import '../widgets/cupangin_widgets.dart';
import 'main_navigation.dart';

class DetailScreen extends StatefulWidget {
  final Fish fish;

  const DetailScreen({super.key, required this.fish});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final FavoritesManager _favoritesManager = FavoritesManager();
  bool _isFollowingSeller = false;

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

  void _openSharePopup(Fish fish) {
    final slug = fish.name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    showCupanginPopup<void>(
      context: context,
      icon: Icons.ios_share_rounded,
      title: 'Share this Betta',
      message:
          'Send this verified Cupangin listing to a friend or fellow collector.',
      content: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: CupanginColors.surfaceSubtle,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: CupanginColors.border),
        ),
        child: Text(
          'cupangin.app/betta/$slug',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: CupanginColors.brandBlue,
          ),
        ),
      ),
      primaryLabel: 'Copy Link',
      secondaryLabel: 'Close',
      onPrimary: () {
        showCupanginToastPopup(
          context,
          message: 'Listing link copied',
          icon: Icons.link_rounded,
        );
      },
    );
  }

  void _openMoreOptionsSheet(Fish fish, bool isFav) {
    showCupanginSheetPopup<void>(
      context: context,
      title: 'Betta Options',
      subtitle: fish.name,
      builder: (sheetContext) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFav
                  ? CupanginColors.brandBlue
                  : CupanginColors.textPrimary,
            ),
            title: Text(
              isFav ? 'Remove from Saved' : 'Save to Favs',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            onTap: () {
              Navigator.of(sheetContext).pop();
              final willBeFav = !_favoritesManager.isFavorite(fish);
              _favoritesManager.toggleFavorite(fish);
              showCupanginToastPopup(
                context,
                message: willBeFav
                    ? 'Saved ${fish.name}'
                    : 'Removed from Saved',
                icon: willBeFav
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                iconColor: willBeFav
                    ? CupanginColors.brandBlue
                    : CupanginColors.textOnDarkMuted,
              );
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.ios_share_rounded),
            title: const Text(
              'Share listing link',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            onTap: () {
              Navigator.of(sheetContext).pop();
              _openSharePopup(fish);
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.verified_user_outlined),
            title: const Text(
              'Live Arrival Guarantee policy',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            onTap: () {
              Navigator.of(sheetContext).pop();
              showCupanginPopup<void>(
                context: context,
                icon: Icons.verified_user_rounded,
                title: 'Live Arrival Guarantee',
                message:
                    'Every Cupangin order ships in oxygenated double-layer bags inside insulated thermal boxes. Record a continuous unboxing video to claim a 100% replacement or refund.',
                primaryLabel: 'Understood',
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fish = widget.fish;
    final isFav = _favoritesManager.isFavorite(fish);

    return Scaffold(
      backgroundColor: CupanginColors.background,
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: CupanginDetailHeader(
              title: 'Betta Details',
              onBack: () => Navigator.pop(context),
              onTrailingTap: () => _openMoreOptionsSheet(fish, isFav),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(CupanginRadius.xl),
                      child: Stack(
                        children: [
                          SizedBox(
                            height: 310,
                            width: double.infinity,
                            child: Image.asset(
                              fish.imagePath,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            height: 76,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.28),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 12,
                            right: 12,
                            child: CupanginCircleIconButton(
                              icon: isFav
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              backgroundColor: isFav
                                  ? CupanginColors.brandBlue
                                  : Colors.white,
                              iconColor: isFav
                                  ? Colors.white
                                  : CupanginColors.textPrimary,
                              semanticLabel: isFav
                                  ? 'Remove from saved'
                                  : 'Save fish',
                              onTap: () {
                                final willBeFav =
                                    !_favoritesManager.isFavorite(fish);
                                _favoritesManager.toggleFavorite(fish);
                                showCupanginToastPopup(
                                  context,
                                  message: willBeFav
                                      ? 'Saved ${fish.name}'
                                      : 'Removed from Saved',
                                  icon: willBeFav
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  iconColor: willBeFav
                                      ? CupanginColors.brandBlue
                                      : CupanginColors.textOnDarkMuted,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: CupanginColors.obsidian,
                            borderRadius: BorderRadius.circular(
                              CupanginRadius.pill,
                            ),
                          ),
                          child: Text(
                            fish.grade,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (fish.discountLabel != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: CupanginColors.brandBlue,
                              borderRadius: BorderRadius.circular(
                                CupanginRadius.pill,
                              ),
                            ),
                            child: Text(
                              fish.discountLabel!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: CupanginColors.aquaTealTint,
                            borderRadius: BorderRadius.circular(
                              CupanginRadius.pill,
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                color: CupanginColors.aquaTeal,
                                size: 15,
                              ),
                              SizedBox(width: 5),
                              Text(
                                'Ready Stock',
                                style: TextStyle(
                                  color: CupanginColors.aquaTeal,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fish.category,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: CupanginColors.brandBlue,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          fish.name,
                          style: const TextStyle(
                            fontFamily: CupanginTheme.displayFontFamily,
                            fontSize: 21,
                            fontWeight: FontWeight.w700,
                            color: CupanginColors.textPrimary,
                            letterSpacing: -0.5,
                            height: 1.22,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                formatRupiah(fish.price),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: CupanginColors.textPrimary,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.star_rounded,
                              size: 18,
                              color: CupanginColors.starGold,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${fish.sellerRating} (${fish.reviewCount})',
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: CupanginColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildSpecTile(
                            'AGE',
                            '${fish.age} mo',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildSpecTile(
                            'SIZE',
                            fish.size,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildSpecTile(
                            'CONDITION',
                            fish.condition,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'About this Betta',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: CupanginColors.textPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      fish.description,
                      style: const TextStyle(
                        fontSize: 14.5,
                        color: CupanginColors.textSecondary,
                        height: 1.55,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(CupanginRadius.lg),
                        border: Border.all(
                          color: CupanginColors.border,
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          BreederMonogramBadge(
                            name: fish.sellerName,
                            dark: true,
                            size: 46,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  fish.sellerName,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: CupanginColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.star_rounded,
                                      size: 14,
                                      color: CupanginColors.textPrimary,
                                    ),
                                    const SizedBox(width: 3),
                                    Expanded(
                                      child: Text(
                                        '${fish.sellerRating} (${fish.sellerReviews}) • ${fish.sellerLocation}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: CupanginColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          CupanginPillChip(
                            label: _isFollowingSeller ? 'Following' : 'Follow',
                            isSelected: _isFollowingSeller,
                            onTap: () {
                              setState(() {
                                _isFollowingSeller = !_isFollowingSeller;
                              });
                              showCupanginToastPopup(
                                context,
                                message: _isFollowingSeller
                                    ? 'Following ${fish.sellerName}'
                                    : 'Unfollowed ${fish.sellerName}',
                                icon: _isFollowingSeller
                                    ? Icons.verified_rounded
                                    : Icons.person_remove_outlined,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Material(
                      color: CupanginColors.brandBlueTint,
                      borderRadius: BorderRadius.circular(CupanginRadius.lg),
                      child: InkWell(
                        onTap: () {
                          showCupanginPopup<void>(
                            context: context,
                            icon: Icons.verified_user_rounded,
                            title: 'Live Arrival Guarantee',
                            message:
                                'Every Cupangin order ships in oxygenated double-layer bags inside insulated thermal boxes. Record a continuous unboxing video to claim a 100% replacement or refund if anything goes wrong.',
                            primaryLabel: 'Understood',
                          );
                        },
                        borderRadius: BorderRadius.circular(CupanginRadius.lg),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            borderRadius:
                                BorderRadius.circular(CupanginRadius.lg),
                            border: Border.all(
                              color: CupanginColors.brandBlue.withValues(
                                alpha: 0.16,
                              ),
                            ),
                          ),
                          child: const Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.verified_user_rounded,
                                color: CupanginColors.brandBlue,
                                size: 22,
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Cupangin Live Arrival Guarantee',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: CupanginColors.brandNavy,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      '100% protected shipping with oxygenated double-bag packaging and unboxing video guarantee.',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: CupanginColors.textSecondary,
                                        height: 1.45,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: CupanginColors.brandBlue,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),

          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: const Border(
                top: BorderSide(color: CupanginColors.border, width: 1),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ChatsScreen(),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 18,
                      ),
                      label: const Text('Chat'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        CartManager().addFish(fish);
                        showCupanginPopup<void>(
                          context: context,
                          icon: Icons.shopping_bag_rounded,
                          title: 'Added to Bag',
                          message:
                              '${fish.name} (${formatRupiah(fish.price)}) is ready in your Cupangin orders bag.',
                          primaryLabel: 'View Orders',
                          secondaryLabel: 'Keep Browsing',
                          onPrimary: () {
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (_) =>
                                    const MainNavigation(initialIndex: 3),
                              ),
                              (route) => false,
                            );
                          },
                        );
                      },
                      icon: const Icon(Icons.shopping_bag_rounded, size: 18),
                      label: const Text('Add to Bag'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecTile(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: CupanginColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(CupanginRadius.md),
        border: Border.all(color: CupanginColors.borderSubtle),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: CupanginColors.textMuted,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: CupanginColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}