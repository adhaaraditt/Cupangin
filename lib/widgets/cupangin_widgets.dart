import 'dart:ui';
import 'package:flutter/material.dart';
import '../data/fish_data.dart';
import '../theme/cupangin_theme.dart';


class CupanginWordmark extends StatelessWidget {
  final double fontSize;
  final Color color;
  final Color? accentColor;

  const CupanginWordmark({
    super.key,
    this.fontSize = 44,
    this.color = Colors.white,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final baseStyle = TextStyle(
      fontFamily: CupanginTheme.displayFontFamily,
      fontSize: fontSize,
      fontWeight: FontWeight.w900,
      letterSpacing: -fontSize * 0.045,
      color: color,
      height: 1.0,
    );

    return Semantics(
      label: 'Cupangin',
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text('cupang', style: baseStyle),
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                Text('ı', style: baseStyle),
                Positioned(
                  top: fontSize * 0.02,
                  child: Transform.rotate(
                    angle: -0.35,
                    child: Container(
                      width: fontSize * 0.22,
                      height: fontSize * 0.16,
                      decoration: BoxDecoration(
                        color: accentColor ?? color,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(fontSize * 0.16),
                          topRight: Radius.circular(fontSize * 0.16),
                          bottomLeft: Radius.circular(fontSize * 0.16),
                          bottomRight: Radius.circular(fontSize * 0.03),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Text('n', style: baseStyle),
          ],
        ),
      ),
    );
  }
}

class CupanginCircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String semanticLabel;
  final Color? backgroundColor;
  final Color? iconColor;
  final double size;
  final double iconSize;
  final bool showBadgeDot;

  const CupanginCircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.semanticLabel,
    this.backgroundColor,
    this.iconColor,
    this.size = 44,
    this.iconSize = 20,
    this.showBadgeDot = false,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: backgroundColor ?? Colors.white,
        shape: const CircleBorder(),
        elevation: 0,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: backgroundColor != null
                    ? Colors.transparent
                    : CupanginColors.border,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  icon,
                  size: iconSize,
                  color: iconColor ?? CupanginColors.textPrimary,
                ),
                if (showBadgeDot)
                  Positioned(
                    top: 10,
                    right: 11,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: CupanginColors.badgeRed,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.4),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CupanginPillChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool isSelected;
  final bool showRedDot;
  final VoidCallback onTap;

  const CupanginPillChip({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.isSelected = false,
    this.showRedDot = false,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isSelected ? CupanginColors.obsidian : Colors.white;
    final fgColor = isSelected ? Colors.white : CupanginColors.textPrimary;

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: Material(
        color: bgColor,
        shape: const StadiumBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(CupanginRadius.pill),
              border: Border.all(
                color: isSelected
                    ? CupanginColors.obsidian
                    : CupanginColors.border,
                width: 1,
              ),
              boxShadow: isSelected
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(icon, size: 17, color: fgColor),
                      if (showRedDot)
                        Positioned(
                          top: -2,
                          right: -3,
                          child: Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: CupanginColors.badgeRed,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 1),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 7),
                ],
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: fgColor,
                    letterSpacing: -0.1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CupanginFloatingNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final int cartCount;

  const CupanginFloatingNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.cartCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
        child: Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(CupanginRadius.pill),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                height: 60,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(CupanginRadius.pill),
                  border: Border.all(
                    color: CupanginColors.border.withValues(alpha: 0.85),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.10),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _NavIconButton(
                      icon: Icons.home_rounded,
                      inactiveIcon: Icons.home_outlined,
                      isSelected: currentIndex == 0,
                      label: 'Home',
                      onTap: () => onTap(0),
                    ),
                    const SizedBox(width: 6),
                    _NavIconButton(
                      icon: Icons.search_rounded,
                      inactiveIcon: Icons.search_rounded,
                      isSelected: currentIndex == 1,
                      label: 'Search',
                      onTap: () => onTap(1),
                    ),
                    const SizedBox(width: 6),
                    _NavIconButton(
                      icon: Icons.grid_view_rounded,
                      inactiveIcon: Icons.grid_view_outlined,
                      isSelected: currentIndex == 2,
                      label: 'Saved',
                      onTap: () => onTap(2),
                    ),
                    const SizedBox(width: 6),
                    _NavIconButton(
                      icon: Icons.inventory_2_rounded,
                      inactiveIcon: Icons.inventory_2_outlined,
                      isSelected: currentIndex == 3,
                      label: 'Orders',
                      badgeCount: cartCount,
                      onTap: () => onTap(3),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavIconButton extends StatelessWidget {
  final IconData icon;
  final IconData inactiveIcon;
  final bool isSelected;
  final String label;
  final int badgeCount;
  final VoidCallback onTap;

  const _NavIconButton({
    required this.icon,
    required this.inactiveIcon,
    required this.isSelected,
    required this.label,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: badgeCount > 0 ? '$label, $badgeCount items' : label,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 52,
            height: 48,
            child: Center(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedScale(
                    scale: isSelected ? 1.08 : 1.0,
                    duration: const Duration(milliseconds: 160),
                    child: Icon(
                      isSelected ? icon : inactiveIcon,
                      size: 25,
                      color: isSelected
                          ? CupanginColors.textPrimary
                          : CupanginColors.textMuted,
                    ),
                  ),
                  if (badgeCount > 0)
                    Positioned(
                      top: -5,
                      right: -7,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1.5,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 17,
                          minHeight: 17,
                        ),
                        decoration: BoxDecoration(
                          color: CupanginColors.brandBlue,
                          borderRadius: BorderRadius.circular(
                            CupanginRadius.pill,
                          ),
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        child: Center(
                          child: Text(
                            '$badgeCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              height: 1.0,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CupanginProductCard extends StatelessWidget {
  final Fish fish;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  const CupanginProductCard({
    super.key,
    required this.fish,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 0.96,
            child: Container(
              decoration: BoxDecoration(
                color: CupanginColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(CupanginRadius.lg),
                border: Border.all(color: CupanginColors.border, width: 1),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(CupanginRadius.lg - 1),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      fish.imagePath,
                      fit: BoxFit.cover,
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 64,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.22),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (fish.discountLabel != null || fish.isBestSeller)
                      Positioned(
                        top: 10,
                        left: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: CupanginColors.brandBlue,
                            borderRadius: BorderRadius.circular(
                              CupanginRadius.pill,
                            ),
                          ),
                          child: Text(
                            fish.discountLabel ?? 'Best Seller',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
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
                        label: isFavorite
                            ? 'Remove ${fish.name} from saved'
                            : 'Save ${fish.name}',
                        child: GestureDetector(
                          onTap: onToggleFavorite,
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
                                  color: isFavorite
                                      ? CupanginColors.brandBlue
                                      : Colors.black.withValues(alpha: 0.42),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.14,
                                      ),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  isFavorite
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
            ),
          ),
          const SizedBox(height: 10),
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
          Text(
            fish.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: CupanginColors.textPrimary,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            formatRupiah(fish.price),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: CupanginColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${fish.grade} • Size ${fish.size}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: CupanginColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class BreederMonogramBadge extends StatelessWidget {
  final String name;
  final bool dark;
  final double size;

  const BreederMonogramBadge({
    super.key,
    required this.name,
    this.dark = false,
    this.size = 42,
  });

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: dark ? CupanginColors.obsidian : CupanginColors.surfaceSubtle,
        shape: BoxShape.circle,
        border: Border.all(
          color: dark ? CupanginColors.obsidian : CupanginColors.border,
          width: 1,
        ),
      ),
      child: Center(
        child: Text(
          _initials,
          style: TextStyle(
            color: dark ? Colors.white : CupanginColors.textPrimary,
            fontSize: size * 0.30,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
      ),
    );
  }
}

class CupanginSymbolMark extends StatelessWidget {
  final double size;
  final Color color;

  const CupanginSymbolMark({
    super.key,
    this.size = 34,
    this.color = CupanginColors.brandBlue,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _CupanginSymbolPainter(color),
    );
  }
}

class _CupanginSymbolPainter extends CustomPainter {
  final Color color;

  const _CupanginSymbolPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.21;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - stroke) / 2;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -2.35,
      4.9,
      false,
      paint,
    );

    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(center.dx - radius * 0.42, center.dy - radius * 0.62),
      stroke * 0.45,
      dotPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CupanginSymbolPainter oldDelegate) =>
      oldDelegate.color != color;
}

class CupanginParcelGraphic extends StatelessWidget {
  final double size;
  final bool opened;

  const CupanginParcelGraphic({
    super.key,
    this.size = 64,
    this.opened = false,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _ParcelPainter(opened: opened),
    );
  }
}

class _ParcelPainter extends CustomPainter {
  final bool opened;

  const _ParcelPainter({required this.opened});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.09)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.47, h * 0.84),
        width: w * 0.72,
        height: h * 0.16,
      ),
      shadowPaint,
    );

    final topPath = Path()
      ..moveTo(w * 0.50, h * 0.20)
      ..lineTo(w * 0.86, h * 0.34)
      ..lineTo(w * 0.50, h * 0.48)
      ..lineTo(w * 0.14, h * 0.34)
      ..close();
    canvas.drawPath(
      topPath,
      Paint()..color = opened ? const Color(0xFFB5804A) : const Color(0xFFE3B786),
    );

    final leftPath = Path()
      ..moveTo(w * 0.14, h * 0.34)
      ..lineTo(w * 0.50, h * 0.48)
      ..lineTo(w * 0.50, h * 0.82)
      ..lineTo(w * 0.14, h * 0.68)
      ..close();
    canvas.drawPath(leftPath, Paint()..color = const Color(0xFFC99763));

    final rightPath = Path()
      ..moveTo(w * 0.50, h * 0.48)
      ..lineTo(w * 0.86, h * 0.34)
      ..lineTo(w * 0.86, h * 0.68)
      ..lineTo(w * 0.50, h * 0.82)
      ..close();
    canvas.drawPath(rightPath, Paint()..color = const Color(0xFFDAA975));

    if (opened) {
      final leftFlap = Path()
        ..moveTo(w * 0.14, h * 0.34)
        ..lineTo(w * 0.50, h * 0.48)
        ..lineTo(w * 0.38, h * 0.56)
        ..lineTo(w * 0.04, h * 0.42)
        ..close();
      canvas.drawPath(leftFlap, Paint()..color = const Color(0xFFE9C295));

      final rightFlap = Path()
        ..moveTo(w * 0.50, h * 0.20)
        ..lineTo(w * 0.86, h * 0.34)
        ..lineTo(w * 0.94, h * 0.22)
        ..lineTo(w * 0.58, h * 0.10)
        ..close();
      canvas.drawPath(rightFlap, Paint()..color = const Color(0xFFE9C295));
    } else {
      final tapePath = Path()
        ..moveTo(w * 0.32, h * 0.27)
        ..lineTo(w * 0.68, h * 0.41)
        ..lineTo(w * 0.63, h * 0.435)
        ..lineTo(w * 0.27, h * 0.295)
        ..close();
      canvas.drawPath(tapePath, Paint()..color = const Color(0xFFB37D49));
    }

    final labelPath = Path()
      ..moveTo(w * 0.64, h * 0.53)
      ..lineTo(w * 0.78, h * 0.48)
      ..lineTo(w * 0.78, h * 0.60)
      ..lineTo(w * 0.64, h * 0.65)
      ..close();
    canvas.drawPath(labelPath, Paint()..color = const Color(0xFFF6F4F0));
  }

  @override
  bool shouldRepaint(covariant _ParcelPainter oldDelegate) =>
      oldDelegate.opened != opened;
}