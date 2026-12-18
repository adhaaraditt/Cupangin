import 'package:flutter/material.dart';
import '../data/favorites_manager.dart';
import '../data/user_session.dart';
import '../theme/cupangin_theme.dart';
import '../widgets/cupangin_motion.dart';
import '../widgets/cupangin_popups.dart';
import '../widgets/cupangin_widgets.dart';
import 'onboarding_welcome_screen.dart';

class ProfileScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigateTab;
  final VoidCallback? onOpenCatalog;

  const ProfileScreen({
    super.key,
    this.onNavigateTab,
    this.onOpenCatalog,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FavoritesManager _favoritesManager = FavoritesManager();
  final UserSession _userSession = UserSession();

  @override
  void initState() {
    super.initState();
    _favoritesManager.addListener(_refresh);
    _userSession.addListener(_refresh);
  }

  @override
  void dispose() {
    _favoritesManager.removeListener(_refresh);
    _userSession.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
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
                showCupanginToastPopup(context, message: 'Profile updated');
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

  void _openQuickProfileMenu(BuildContext anchorContext) {
    showCupanginAnchoredMenu(
      anchorContext: anchorContext,
      title: 'Quick Settings',
      options: [
        CupanginMenuOption(
          label: 'Notifications & Tracking',
          icon: Icons.notifications_none_rounded,
          onTap: _openSettingsPopup,
        ),
        CupanginMenuOption(
          label: 'Shipping Address',
          subtitle: _userSession.shippingAddress,
          icon: Icons.location_on_outlined,
          onTap: _openAddressPopup,
        ),
        CupanginMenuOption(
          label: 'Edit Profile',
          icon: Icons.edit_outlined,
          onTap: _openEditProfilePopup,
        ),
        CupanginMenuOption(
          label: 'Log out',
          icon: Icons.logout_rounded,
          destructive: true,
          onTap: _openLogoutConfirmation,
        ),
      ],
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CupanginColors.pageBg,
      body: SafeArea(
        bottom: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Profile',
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                ),
                CupanginCircleIconButton(
                  icon: Icons.edit_outlined,
                  semanticLabel: 'Edit profile',
                  onTap: _openEditProfilePopup,
                ),
                const SizedBox(width: 8),
                Builder(
                  builder: (settingsCtx) => CupanginCircleIconButton(
                    icon: Icons.tune_rounded,
                    semanticLabel: 'Settings',
                    onTap: () => _openQuickProfileMenu(settingsCtx),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                onTap: _openEditProfilePopup,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: CupanginColors.borderSubtle),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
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
                                fontFamily: CupanginTheme.displayFontFamily,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: CupanginColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _userSession.email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                color: CupanginColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: CupanginColors.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    value: '5',
                    label: 'ORDERS',
                    valueColor: CupanginColors.textPrimary,
                    onTap: () => widget.onNavigateTab?.call(1),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    value: '${_favoritesManager.favoritesCount}',
                    label: 'FAVORITES',
                    valueColor: CupanginColors.brandBlue,
                    onTap: () => widget.onNavigateTab?.call(2),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            Container(
              padding: const EdgeInsets.all(20),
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
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Sell your bettas on Cupangin',
                    style: TextStyle(
                      fontFamily: CupanginTheme.displayFontFamily,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Reach collectors across Indonesia with protected oxygen shipping.',
                    style: TextStyle(
                      fontSize: 13,
                      color: CupanginColors.promoOnBlueMuted,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  CupanginPressable(
                    onTap: () {
                      showCupanginPopup<void>(
                        context: context,
                        icon: Icons.storefront_rounded,
                        title: 'Cupangin Partner',
                        message:
                            'Breeder onboarding opens soon! Register interest to receive verified badges and insulated courier rates.',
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
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: CupanginColors.promoYellow,
                        borderRadius: BorderRadius.circular(
                          CupanginRadius.pill,
                        ),
                      ),
                      child: const Text(
                        'Start Selling',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: CupanginColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: CupanginColors.borderSubtle),
              ),
              child: Column(
                children: [
                  _buildMenuItem(
                    icon: Icons.inventory_2_outlined,
                    title: 'My Orders',
                    onTap: () => widget.onNavigateTab?.call(1),
                  ),
                  const Divider(
                    height: 1,
                    indent: 62,
                    color: CupanginColors.borderSubtle,
                  ),
                  _buildMenuItem(
                    icon: Icons.favorite_border_rounded,
                    title: 'My Favorites',
                    onTap: () => widget.onNavigateTab?.call(2),
                  ),
                  const Divider(
                    height: 1,
                    indent: 62,
                    color: CupanginColors.borderSubtle,
                  ),
                  _buildMenuItem(
                    icon: Icons.location_on_outlined,
                    title: 'Shipping Address',
                    onTap: _openAddressPopup,
                  ),
                  const Divider(
                    height: 1,
                    indent: 62,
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
            const SizedBox(height: 18),

            OutlinedButton.icon(
              onPressed: _openLogoutConfirmation,
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: CupanginColors.destructive,
                side: BorderSide(
                  color: CupanginColors.destructive.withValues(alpha: 0.3),
                ),
              ),
              icon: const Icon(Icons.logout_rounded, size: 19),
              label: const Text('Log out'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String value,
    required String label,
    required Color valueColor,
    required VoidCallback onTap,
  }) {
    return CupanginPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: CupanginColors.borderSubtle),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: valueColor,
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
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: CupanginColors.brandBlueTint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: CupanginColors.brandBlue, size: 19),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 14.5,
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