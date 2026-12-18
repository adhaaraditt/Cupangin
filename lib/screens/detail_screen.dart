import 'package:flutter/material.dart';
import '../data/cart_manager.dart';
import '../data/favorites_manager.dart';
import '../data/fish_data.dart';
import '../theme/cupangin_theme.dart';
import '../widgets/cupangin_motion.dart';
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
    _favoritesManager.addListener(_refresh);
  }

  @override
  void dispose() {
    _favoritesManager.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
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
          color: CupanginColors.pageBg,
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

  void _openMoreOptionsMenu(BuildContext anchorContext, Fish fish, bool isFav) {
    showCupanginAnchoredMenu(
      anchorContext: anchorContext,
      title: 'Betta Options',
      options: [
        CupanginMenuOption(
          label: isFav ? 'Remove from Favorites' : 'Add to Favorites',
          icon: isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          selected: isFav,
          onTap: () {
            final willBeFav = !_favoritesManager.isFavorite(fish);
            _favoritesManager.toggleFavorite(fish);
            showCupanginToastPopup(
              context,
              message: willBeFav
                  ? 'Added to Favorites'
                  : 'Removed from Favorites',
              icon: willBeFav
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              iconColor: willBeFav
                  ? CupanginColors.heartRed
                  : CupanginColors.textOnDarkMuted,
            );
          },
        ),
        CupanginMenuOption(
          label: 'Share listing link',
          icon: Icons.ios_share_rounded,
          onTap: () => _openSharePopup(fish),
        ),
        CupanginMenuOption(
          label: 'Live Arrival Guarantee',
          icon: Icons.verified_user_outlined,
          onTap: () {
            showCupanginPopup<void>(
              context: context,
              anchorContext: anchorContext,
              icon: Icons.verified_user_rounded,
              title: 'Live Arrival Guarantee',
              message:
                  'Every Cupangin order ships in oxygenated double-layer bags inside insulated thermal boxes. Record a continuous unboxing video to claim a 100% replacement or refund.',
              primaryLabel: 'Understood',
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final fish = widget.fish;
    final isFav = _favoritesManager.isFavorite(fish);

    return Scaffold(
      backgroundColor: CupanginColors.pageBg,
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: CupanginLightTopBar(
              title: 'Betta Details',
              onBack: () => Navigator.pop(context),
              trailingIcon: Icons.more_vert_rounded,
              trailingLabel: 'More options',
              onTrailingTap: () {},
              onTrailingTapWithContext: (btnCtx) =>
                  _openMoreOptionsMenu(btnCtx, fish, isFav),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: CupanginColors.borderSubtle),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Stack(
                        children: [
                          SizedBox(
                            height: 290,
                            width: double.infinity,
                            child: Image.asset(
                              fish.imagePath,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 10,
                            right: 10,
                            child: CupanginCircleIconButton(
                              icon: isFav
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              iconColor: isFav
                                  ? CupanginColors.heartRed
                                  : CupanginColors.textPrimary,
                              semanticLabel: isFav
                                  ? 'Remove from favorites'
                                  : 'Add to favorites',
                              onTap: () {
                                final willBeFav =
                                    !_favoritesManager.isFavorite(fish);
                                _favoritesManager.toggleFavorite(fish);
                                showCupanginToastPopup(
                                  context,
                                  message: willBeFav
                                      ? 'Added to Favorites'
                                      : 'Removed from Favorites',
                                  icon: willBeFav
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  iconColor: willBeFav
                                      ? CupanginColors.heartRed
                                      : CupanginColors.textOnDarkMuted,
                                );
                              },
                            ),
                          ),
                          Positioned(
                            left: 12,
                            bottom: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    CupanginColors.promoBlueStart,
                                    CupanginColors.promoBlueEnd,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(
                                  CupanginRadius.pill,
                                ),
                              ),
                              child: Text(
                                formatRupiah(fish.price),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: CupanginColors.brandBlueTint,
                          borderRadius: BorderRadius.circular(
                            CupanginRadius.pill,
                          ),
                        ),
                        child: Text(
                          fish.grade,
                          style: const TextStyle(
                            color: CupanginColors.brandBlue,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(
                            CupanginRadius.pill,
                          ),
                          border: Border.all(
                            color: CupanginColors.borderSubtle,
                          ),
                        ),
                        child: Text(
                          '${fish.stockCount} Bettas Left',
                          style: const TextStyle(
                            color: CupanginColors.stockOrange,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: CupanginColors.starGold,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${fish.sellerRating} (${fish.reviewCount})',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: CupanginColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Text(
                    fish.name,
                    style: const TextStyle(
                      fontFamily: CupanginTheme.displayFontFamily,
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      color: CupanginColors.textPrimary,
                      letterSpacing: -0.4,
                      height: 1.22,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(child: _buildSpecCard('AGE', '${fish.age} mo')),
                      const SizedBox(width: 10),
                      Expanded(child: _buildSpecCard('SIZE', fish.size)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildSpecCard('CONDITION', fish.condition),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: CupanginColors.borderSubtle),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'About this Betta',
                          style: TextStyle(
                            fontFamily: CupanginTheme.displayFontFamily,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: CupanginColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          fish.description,
                          style: const TextStyle(
                            fontSize: 14,
                            color: CupanginColors.textSecondary,
                            height: 1.55,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: CupanginColors.borderSubtle),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: CupanginColors.brandBlueTint,
                          child: Text(
                            fish.sellerName.substring(0, 2).toUpperCase(),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: CupanginColors.brandBlue,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                fish.sellerName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: CupanginColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${fish.sellerLocation} • ${fish.sellerRating} ★',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: CupanginColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: () {
                            setState(
                              () => _isFollowingSeller = !_isFollowingSeller,
                            );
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
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(84, 38),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            backgroundColor: _isFollowingSeller
                                ? CupanginColors.brandBlue
                                : Colors.white,
                            foregroundColor: _isFollowingSeller
                                ? Colors.white
                                : CupanginColors.brandBlue,
                            side: const BorderSide(
                              color: CupanginColors.brandBlue,
                            ),
                          ),
                          child: Text(
                            _isFollowingSeller ? 'Following' : 'Follow',
                            style: const TextStyle(fontSize: 12.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Material(
                    color: CupanginColors.brandBlueTint,
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      onTap: () {
                        showCupanginPopup<void>(
                          context: context,
                          icon: Icons.verified_user_rounded,
                          title: 'Live Arrival Guarantee',
                          message:
                              'Every Cupangin order ships in oxygenated double-layer bags inside insulated thermal boxes. Record an unboxing video for 100% protection.',
                          primaryLabel: 'Understood',
                        );
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: const Padding(
                        padding: EdgeInsets.all(14),
                        child: Row(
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
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: CupanginColors.brandNavy,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    '100% protected oxygen thermal shipping.',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: CupanginColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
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
          
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: CupanginColors.borderSubtle),
              ),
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
                          cupanginPageRoute<void>(const ChatsScreen()),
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
                    child: Builder(
                      builder: (addCtx) => CupanginPressable(
                        onTap: () {
                          CartManager().addFish(fish);
                          showCupanginPopup<void>(
                            context: context,
                            anchorContext: addCtx,
                            icon: Icons.shopping_bag_rounded,
                            title: 'Added to Cart',
                            message:
                                '${fish.name} (${formatRupiah(fish.price)}) is now in your Cupangin cart.',
                            primaryLabel: 'View Cart',
                            secondaryLabel: 'Keep Browsing',
                            onPrimary: () {
                              Navigator.of(context).pushAndRemoveUntil(
                                cupanginPageRoute<void>(
                                  const MainNavigation(initialIndex: 1),
                                ),
                                (route) => false,
                              );
                            },
                          );
                        },
                        child: Container(
                          height: 52,
                          decoration: BoxDecoration(
                            color: CupanginColors.brandBlue,
                            borderRadius: BorderRadius.circular(
                              CupanginRadius.pill,
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.shopping_bag_rounded,
                                size: 18,
                                color: Colors.white,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Add to Cart',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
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
    );
  }

  Widget _buildSpecCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: CupanginColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}