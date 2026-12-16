import 'package:flutter/material.dart';
import '../data/cart_manager.dart';
import '../data/favorites_manager.dart';
import '../data/user_session.dart';
import '../theme/cupangin_theme.dart';
import '../widgets/cupangin_headers.dart';
import '../widgets/cupangin_popups.dart';
import '../widgets/cupangin_widgets.dart';
import 'favorites_screen.dart';
import 'onboarding_welcome_screen.dart';

class ProfileScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigateTab;

  const ProfileScreen({super.key, this.onNavigateTab});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FavoritesManager _favoritesManager = FavoritesManager();
  final UserSession _userSession = UserSession();

  @override
  void initState() {
    super.initState();
    _favoritesManager.addListener(_onFavoritesChanged);
    _userSession.addListener(_onFavoritesChanged);
  }

  @override
  void dispose() {
    _favoritesManager.removeListener(_onFavoritesChanged);
    _userSession.removeListener(_onFavoritesChanged);
    super.dispose();
  }

  void _onFavoritesChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _openEditProfilePopup() {
    final controller = TextEditingController(text: _userSession.displayName);
    showCupanginSheetPopup<void>(
      context: context,
      title: 'Edit profile',
      subtitle: 'Update how breeders see your name on Cupangin',
      builder: (sheetContext) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: controller,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(hintText: 'Your Name'),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              final next = controller.text.trim();
              if (next.isNotEmpty) {
                _userSession.setDisplayName(next);
                Navigator.of(sheetContext).pop();
                showCupanginToastPopup(
                  context,
                  message: 'Profile updated',
                );
              }
            },
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );
  }

  void _openAddressPopup() {
    const cities = [
      'South Jakarta, DKI Jakarta',
      'Bandung, West Java',
      'Surabaya, East Java',
      'Sleman, DI Yogyakarta',
    ];
    showCupanginSheetPopup<void>(
      context: context,
      title: 'Shipping address',
      subtitle: 'Select your default live-shipping destination',
      builder: (sheetContext) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: cities.map((city) {
          final selected = _userSession.shippingAddress == city;
          return ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              Icons.location_on_rounded,
              color: selected
                  ? CupanginColors.brandBlue
                  : CupanginColors.textMuted,
            ),
            title: Text(
              city,
              style: TextStyle(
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
              _userSession.setShippingAddress(city);
              Navigator.of(sheetContext).pop();
              showCupanginToastPopup(
                context,
                message: 'Shipping set to $city',
                icon: Icons.location_on_rounded,
              );
            },
          );
        }).toList(),
      ),
    );
  }

  void _openSettingsPopup() {
    showCupanginSheetPopup<void>(
      context: context,
      title: 'Settings',
      subtitle: 'Notifications and Cupangin delivery preferences',
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeThumbColor: CupanginColors.brandBlue,
                title: const Text(
                  'Live delivery tracking alerts',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
                ),
                subtitle: const Text(
                  'Notify when bettas are packed and out for delivery',
                  style: TextStyle(fontSize: 12.5),
                ),
                value: _userSession.notificationsEnabled,
                onChanged: (val) {
                  _userSession.setNotificationsEnabled(val);
                  setSheetState(() {});
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeThumbColor: CupanginColors.brandBlue,
                title: const Text(
                  'Auto-sync order emails',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
                ),
                subtitle: const Text(
                  'Detect shipping receipts automatically',
                  style: TextStyle(fontSize: 12.5),
                ),
                value: _userSession.trackingConnected,
                onChanged: (val) {
                  _userSession.setTrackingConnected(val);
                  setSheetState(() {});
                },
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  showCupanginToastPopup(
                    this.context,
                    message: 'Preferences saved',
                  );
                },
                child: const Text('Done'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openLogoutConfirmation() {
    showCupanginPopup<void>(
      context: context,
      icon: Icons.logout_rounded,
      iconColor: CupanginColors.destructive,
      iconBackground: CupanginColors.destructiveTint,
      title: 'Log out?',
      message:
          'You can sign back in anytime with your email to access saved bettas and order tracking.',
      primaryLabel: 'Log out',
      secondaryLabel: 'Cancel',
      isPrimaryDestructive: true,
      onPrimary: () {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => const OnboardingWelcomeScreen(),
          ),
          (route) => false,
        );
      },
    );
  }

  void _openSaved() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FavoritesScreen(
          showBackButton: true,
          onNavigateTab: (index) {
            Navigator.pop(context);
            widget.onNavigateTab?.call(index);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.canPop(context);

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
                  title: 'Profile',
                  subtitle: 'Cupangin collector account',
                  onBack: canPop ? () => Navigator.pop(context) : null,
                  secondaryActionIcon: Icons.edit_outlined,
                  secondaryActionLabel: 'Edit profile',
                  onSecondaryAction: _openEditProfilePopup,
                  primaryActionIcon: Icons.tune_rounded,
                  primaryActionLabel: 'Settings',
                  onPrimaryAction: _openSettingsPopup,
                  bottomChild: Material(
                    color: CupanginColors.obsidianElevated,
                    borderRadius: BorderRadius.circular(CupanginRadius.lg),
                    child: InkWell(
                      onTap: _openEditProfilePopup,
                      borderRadius: BorderRadius.circular(CupanginRadius.lg),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(CupanginRadius.lg),
                          border: Border.all(
                            color: CupanginColors.obsidianBorder,
                          ),
                        ),
                        child: Row(
                          children: [
                            Stack(
                              children: [
                                Container(
                                  width: 58,
                                  height: 58,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: CupanginColors.brandBlue,
                                      width: 2.2,
                                    ),
                                    image: const DecorationImage(
                                      image: AssetImage('assets/img/login.jpg'),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      color: CupanginColors.brandBlue,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: CupanginColors.obsidianElevated,
                                        width: 2,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.edit_rounded,
                                      color: Colors.white,
                                      size: 11,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _userSession.displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 17.5,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    _userSession.email,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: CupanginColors.textOnDarkMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: CupanginColors.textOnDarkMuted,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  18,
                  16,
                  CupanginSpacing.bottomNavClearance,
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([

                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          value: '5',
                          label: 'FISH BOUGHT',
                          valueColor: CupanginColors.textPrimary,
                          onTap: () => widget.onNavigateTab?.call(3),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          value: '${_favoritesManager.favoritesCount}',
                          label: 'SAVED BETTAS',
                          valueColor: CupanginColors.brandBlue,
                          onTap: _openSaved,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: CupanginColors.obsidian,
                      borderRadius: BorderRadius.circular(CupanginRadius.xl),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: CupanginColors.obsidianElevated,
                            borderRadius: BorderRadius.circular(
                              CupanginRadius.pill,
                            ),
                          ),
                          child: const Text(
                            'CUPANGIN PARTNER',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: CupanginColors.textOnDarkMuted,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Sell your bettas on Cupangin',
                          style: TextStyle(
                            fontFamily: CupanginTheme.displayFontFamily,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Reach thousands of collectors across Indonesia with protected live shipping.',
                          style: TextStyle(
                            fontSize: 13.5,
                            color: CupanginColors.textOnDarkMuted,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 18),
                        ElevatedButton(
                          onPressed: () {
                            showCupanginPopup<void>(
                              context: context,
                              icon: Icons.storefront_rounded,
                              title: 'Cupangin Partner',
                              message:
                                  'Breeder onboarding opens soon! Register interest to get verified seller badges and insulated courier rates.',
                              primaryLabel: 'Notify Me',
                              secondaryLabel: 'Close',
                              onPrimary: () {
                                showCupanginToastPopup(
                                  context,
                                  message: 'Added to partner waitlist',
                                  icon: Icons.verified_rounded,
                                );
                              },
                            );
                          },
                          child: const Text('Start Selling'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(CupanginRadius.lg),
                      border: Border.all(color: CupanginColors.border),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _buildMenuItem(
                          icon: Icons.inventory_2_outlined,
                          title: 'My Orders',
                          onTap: () => widget.onNavigateTab?.call(3),
                        ),
                        const Divider(
                          height: 1,
                          indent: 66,
                          color: CupanginColors.borderSubtle,
                        ),
                        _buildMenuItem(
                          icon: Icons.favorite_outline_rounded,
                          title: 'Saved & Collections',
                          onTap: _openSaved,
                        ),
                        const Divider(
                          height: 1,
                          indent: 66,
                          color: CupanginColors.borderSubtle,
                        ),
                        _buildMenuItem(
                          icon: Icons.location_on_outlined,
                          title: 'Shipping Address',
                          onTap: _openAddressPopup,
                        ),
                        const Divider(
                          height: 1,
                          indent: 66,
                          color: CupanginColors.borderSubtle,
                        ),
                        _buildMenuItem(
                          icon: Icons.settings_outlined,
                          title: 'Settings',
                          onTap: _openSettingsPopup,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  OutlinedButton.icon(
                    onPressed: _openLogoutConfirmation,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: CupanginColors.destructive,
                      side: BorderSide(
                        color: CupanginColors.destructive.withValues(
                          alpha: 0.35,
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.logout_rounded, size: 19),
                    label: const Text('Log out'),
                  ),
                ]),
                ),
              ),
            ],
          ),

          if (canPop)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: CupanginFloatingNavBar(
                currentIndex: 0,
                cartCount: CartManager().items.length,
                onTap: (index) {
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

  Widget _buildStatCard({
    required String value,
    required String label,
    required Color valueColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(CupanginRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(CupanginRadius.lg),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(CupanginRadius.lg),
            border: Border.all(color: CupanginColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: valueColor,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: CupanginColors.textMuted,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: CupanginColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: CupanginColors.textPrimary,
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: CupanginColors.textPrimary,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: CupanginColors.textMuted,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}