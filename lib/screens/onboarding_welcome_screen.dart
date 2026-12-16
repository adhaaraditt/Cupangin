import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/fish_data.dart';
import '../theme/cupangin_theme.dart';
import '../widgets/cupangin_widgets.dart';
import 'auth_sheet.dart';

class OnboardingWelcomeScreen extends StatefulWidget {
  const OnboardingWelcomeScreen({super.key});

  @override
  State<OnboardingWelcomeScreen> createState() =>
      _OnboardingWelcomeScreenState();
}

class _OnboardingWelcomeScreenState extends State<OnboardingWelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _orbitController;
  Timer? _headlineTimer;
  Timer? _buttonTimer;
  bool _showHeadline = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 26),
    )..repeat();

    _headlineTimer = Timer.periodic(const Duration(milliseconds: 2600), (_) {
      if (mounted) {
        setState(() => _showHeadline = !_showHeadline);
      }
    });
  }

  @override
  void dispose() {
    _headlineTimer?.cancel();
    _buttonTimer?.cancel();
    _orbitController.dispose();
    super.dispose();
  }

  void _handleGetStarted() {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    _buttonTimer?.cancel();
    _buttonTimer = Timer(const Duration(milliseconds: 420), () {
      if (!mounted) return;
      setState(() => _isLoading = false);
      showCupanginAuthSheet(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      backgroundColor: CupanginColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 14, bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Powered by ',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: CupanginColors.textSecondary,
                    ),
                  ),
                  Icon(
                    Icons.verified_rounded,
                    size: 16,
                    color: CupanginColors.obsidian,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'cupangin',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      fontStyle: FontStyle.italic,
                      color: CupanginColors.textPrimary,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final centerX = constraints.maxWidth / 2;
                  final centerY = constraints.maxHeight / 2;
                  final radiusX = (constraints.maxWidth * 0.41).clamp(115.0, 175.0);
                  final radiusY = (constraints.maxHeight * 0.34).clamp(120.0, 195.0);

                  return Stack(
                    clipBehavior: Clip.hardEdge,
                    children: [
                      AnimatedBuilder(
                        animation: _orbitController,
                        builder: (context, _) {
                          final progress = reduceMotion
                              ? 0.0
                              : _orbitController.value * 2 * math.pi;

                          return Stack(
                            children: [
                              for (int i = 0; i < fishList.length; i++)
                                _buildOrbitTile(
                                  fish: fishList[i],
                                  index: i,
                                  total: fishList.length,
                                  angleOffset: progress,
                                  centerX: centerX,
                                  centerY: centerY,
                                  radiusX: radiusX,
                                  radiusY: radiusY,
                                ),
                            ],
                          );
                        },
                      ),

                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 420),
                            transitionBuilder: (child, animation) {
                              return FadeTransition(
                                opacity: animation,
                                child: ScaleTransition(
                                  scale: Tween<double>(begin: 0.96, end: 1.0)
                                      .animate(animation),
                                  child: child,
                                ),
                              );
                            },
                            child: _showHeadline
                                ? const Text(
                                    'Discover your next\nfavorite betta',
                                    key: ValueKey('headline'),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily:
                                          CupanginTheme.displayFontFamily,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w700,
                                      color: CupanginColors.textPrimary,
                                      letterSpacing: -0.5,
                                      height: 1.22,
                                    ),
                                  )
                                : const CupanginWordmark(
                                    key: ValueKey('wordmark'),
                                    fontSize: 44,
                                    color: CupanginColors.brandBlue,
                                  ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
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
                      onPressed: _handleGetStarted,
                      child: _isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.6,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : const Text(
                              'Get Started',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text.rich(
                    TextSpan(
                      text: 'By proceeding to use Cupangin, you agree to our\n',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: CupanginColors.textSecondary,
                        height: 1.45,
                      ),
                      children: [
                        TextSpan(
                          text: 'terms of service',
                          style: TextStyle(
                            color: CupanginColors.brandBlue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextSpan(text: ' and '),
                        TextSpan(
                          text: 'privacy policy',
                          style: TextStyle(
                            color: CupanginColors.brandBlue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextSpan(text: '.'),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrbitTile({
    required Fish fish,
    required int index,
    required int total,
    required double angleOffset,
    required double centerX,
    required double centerY,
    required double radiusX,
    required double radiusY,
  }) {
    final angle = (index / total) * 2 * math.pi + angleOffset - math.pi / 2;
    final tileSize = index.isEven ? 78.0 : 68.0;
    final x = centerX + math.cos(angle) * radiusX - tileSize / 2;
    final y = centerY + math.sin(angle) * radiusY - tileSize / 2;
    final tilt = math.sin(angle) * 0.14;
    final isCircle = index % 3 == 1;

    return Positioned(
      left: x,
      top: y,
      child: Transform.rotate(
        angle: tilt,
        child: Container(
          width: tileSize,
          height: tileSize,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: isCircle ? null : BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.10),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: isCircle
              ? ClipOval(
                  child: Image.asset(fish.imagePath, fit: BoxFit.cover),
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(17),
                  child: Image.asset(fish.imagePath, fit: BoxFit.cover),
                ),
        ),
      ),
    );
  }
}