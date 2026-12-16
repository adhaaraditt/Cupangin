import 'package:flutter/material.dart';
import '../data/fish_data.dart';
import '../data/user_session.dart';
import '../theme/cupangin_theme.dart';
import '../widgets/cupangin_widgets.dart';
import 'main_navigation.dart';

class OnboardingStepsScreen extends StatefulWidget {
  final int initialStep;

  const OnboardingStepsScreen({super.key, this.initialStep = 0});

  @override
  State<OnboardingStepsScreen> createState() => _OnboardingStepsScreenState();
}

class _OnboardingStepsScreenState extends State<OnboardingStepsScreen> {
  late int _currentStep;
  String? _selectedPreference;

  @override
  void initState() {
    super.initState();
    _currentStep = widget.initialStep;
  }

  void _nextStep() {
    if (_currentStep < 2) {
      setState(() => _currentStep++);
    } else {
      _finishOnboarding();
    }
  }

  void _finishOnboarding() {
    if (_selectedPreference != null) {
      UserSession().setShoppingPreference(_selectedPreference!);
    }
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, _, _) => const MainNavigation(
          showInitialSkeleton: true,
        ),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CupanginColors.background,
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: switch (_currentStep) {
            0 => _buildConnectEmailStep(),
            1 => _buildTrackingUpdatesStep(),
            _ => _buildShoppingForStep(),
          },
        ),
      ),
    );
  }

  Widget _buildConnectEmailStep() {
    return Column(
      key: const ValueKey('step_connect_email'),
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 12, 0),
            child: TextButton(
              onPressed: _nextStep,
              style: TextButton.styleFrom(
                foregroundColor: CupanginColors.textPrimary,
                minimumSize: const Size(48, 44),
              ),
              child: const Text(
                'Skip',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 18),
                const Text(
                  'Track all of your orders in one\nplace',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: CupanginTheme.displayFontFamily,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: CupanginColors.textPrimary,
                    letterSpacing: -0.5,
                    height: 1.24,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Connect the email you use for online shopping to track your orders with Cupangin.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: CupanginColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 36),

                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 310),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 9,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 18,
                      mainAxisSpacing: 18,
                    ),
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: CupanginColors.surfaceSubtle,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: CupanginColors.borderSubtle,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(13),
                            child: Image.asset(
                              fishList.first.imagePath,
                              fit: BoxFit.cover,
                            ),
                          ),
                        );
                      }
                      return const Center(
                        child: CupanginParcelGraphic(size: 72),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),

        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    UserSession().setTrackingConnected(true);
                    _nextStep();
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Text(
                            'G',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: CupanginColors.brandBlue,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Connect Google',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                "We'll only use shopping-related emails for order\ntracking.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  color: CupanginColors.textSecondary,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTrackingUpdatesStep() {
    final fish = fishList.first;

    return Column(
      key: const ValueKey('step_tracking_updates'),
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 12, 0),
            child: TextButton(
              onPressed: _nextStep,
              style: TextButton.styleFrom(
                foregroundColor: CupanginColors.textPrimary,
                minimumSize: const Size(48, 44),
              ),
              child: const Text(
                'Skip',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),

        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const SizedBox(height: 28),
                const Text(
                  'Follow your order every step\nof the way',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: CupanginTheme.displayFontFamily,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: CupanginColors.textPrimary,
                    letterSpacing: -0.5,
                    height: 1.24,
                  ),
                ),
                const Spacer(),

                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: CupanginColors.borderSubtle),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.07),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: CupanginColors.surfaceSubtle,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            fish.imagePath,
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
                              fish.sellerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: CupanginColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Delivered',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: CupanginColors.textPrimary,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    height: 3,
                                    decoration: BoxDecoration(
                                      color: CupanginColors.brandBlue,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: CupanginColors.brandBlue,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Delivered 2 hours ago',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: CupanginColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      const CupanginParcelGraphic(size: 60, opened: true),
                    ],
                  ),
                ),
                const Spacer(flex: 2),
              ],
            ),
          ),
        ),

        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    UserSession().setNotificationsEnabled(true);
                    _nextStep();
                  },
                  child: const Text(
                    'Get tracking updates',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'We will also send you updates with information about your orders,\nspecial offers, and news.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  color: CupanginColors.textSecondary,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildShoppingForStep() {
    return SingleChildScrollView(
      key: const ValueKey('step_shopping_for'),
      child: Column(
        children: [
          SizedBox(
            height: 264,
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                _buildStaggeredBettaCollage(),
                Positioned(
                  top: 8,
                  right: 12,
                  child: TextButton(
                    onPressed: _finishOnboarding,
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.90),
                      foregroundColor: CupanginColors.textPrimary,
                      shape: const StadiumBorder(),
                      minimumSize: const Size(56, 40),
                    ),
                    child: const Text(
                      'Skip',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'What are you\nshopping for?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: CupanginTheme.displayFontFamily,
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: CupanginColors.textPrimary,
                letterSpacing: -0.5,
                height: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 28),
            child: Text(
              "We'll show you breeders and bettas\nthat match your style and interests",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: CupanginColors.textSecondary,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 26),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _PreferencePill(
                        label: 'Plakat',
                        selected: _selectedPreference == 'Plakat',
                        onTap: () =>
                            setState(() => _selectedPreference = 'Plakat'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _PreferencePill(
                        label: 'Halfmoon',
                        selected: _selectedPreference == 'Halfmoon',
                        onTap: () =>
                            setState(() => _selectedPreference = 'Halfmoon'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _PreferencePill(
                  label: 'Everything',
                  selected: _selectedPreference == 'Everything',
                  onTap: () =>
                      setState(() => _selectedPreference = 'Everything'),
                ),
                const SizedBox(height: 18),

                AnimatedOpacity(
                  opacity: _selectedPreference != null ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 220),
                  child: IgnorePointer(
                    ignoring: _selectedPreference == null,
                    child: Center(
                      child: TextButton(
                        onPressed: _finishOnboarding,
                        style: TextButton.styleFrom(
                          foregroundColor: CupanginColors.textPrimary,
                          minimumSize: const Size(120, 48),
                        ),
                        child: const Text(
                          'Next',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStaggeredBettaCollage() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final colWidth = (constraints.maxWidth / 3.7).clamp(84.0, 118.0);
        return OverflowBox(
          maxWidth: colWidth * 5 + 48,
          alignment: Alignment.topCenter,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 42),
                child: Column(
                  children: [
                    _CollageTile(fishList[2].imagePath, colWidth, 84),
                    const SizedBox(height: 8),
                    _CollageTile(fishList[4].imagePath, colWidth, 88),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(top: 22),
                child: Column(
                  children: [
                    _CollageTile(fishList[0].imagePath, colWidth, 94),
                    const SizedBox(height: 8),
                    _CollageTile(fishList[5].imagePath, colWidth, 96),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                children: [
                  _CollageTile(fishList[1].imagePath, colWidth, 82),
                  const SizedBox(height: 8),
                  _CollageTile(fishList[3].imagePath, colWidth, 82),
                  const SizedBox(height: 8),
                  _CollageTile('assets/img/login.jpg', colWidth, 82),
                ],
              ),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Column(
                  children: [
                    _CollageTile(fishList[4].imagePath, colWidth, 92),
                    const SizedBox(height: 8),
                    _CollageTile(fishList[0].imagePath, colWidth, 92),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(top: 46),
                child: Column(
                  children: [
                    _CollageTile(fishList[5].imagePath, colWidth, 84),
                    const SizedBox(height: 8),
                    _CollageTile(fishList[2].imagePath, colWidth, 84),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CollageTile extends StatelessWidget {
  final String imagePath;
  final double width;
  final double height;

  const _CollageTile(this.imagePath, this.width, this.height);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: CupanginColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(imagePath, fit: BoxFit.cover),
    );
  }
}

class _PreferencePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PreferencePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? Colors.black : Colors.white,
        shape: const StadiumBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(CupanginRadius.pill),
              border: Border.all(
                color: selected ? Colors.black : CupanginColors.border,
                width: 1.2,
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : CupanginColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}