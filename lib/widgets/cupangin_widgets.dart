import 'package:flutter/material.dart';
import '../data/fish_data.dart';
import '../theme/cupangin_theme.dart';
import 'cupangin_motion.dart';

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
      child: CupanginPressable(
        onTap: onTap,
        child: Material(
          color: backgroundColor ?? Colors.white,
          shape: const CircleBorder(),
          elevation: 0,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: backgroundColor != null
                    ? Colors.transparent
                    : CupanginColors.controlBorder,
                width: 1.1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.045),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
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
                    top: 9,
                    right: 9,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: CupanginColors.heartRed,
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

class CupanginEcomProductCard extends StatelessWidget {
  final Fish fish;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  const CupanginEcomProductCard({
    super.key,
    required this.fish,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return CupanginPressable(
      onTap: onTap,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: CupanginColors.borderSubtle, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.035),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 1.12,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(fish.imagePath, fit: BoxFit.cover),
                      Positioned(
                        top: 2,
                        right: 2,
                        child: Semantics(
                          button: true,
                          label: isFavorite
                              ? 'Remove ${fish.name} from favorites'
                              : 'Add ${fish.name} to favorites',
                          child: CupanginPressable(
                            onTap: onToggleFavorite,
                            behavior: HitTestBehavior.opaque,
                            child: SizedBox(
                              width: 44,
                              height: 44,
                              child: Center(
                                child: AnimatedContainer(
                                  duration: CupanginMotion.fast,
                                  curve: CupanginMotion.easeOut,
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.94),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.10),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    isFavorite
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    size: 16,
                                    color: isFavorite
                                        ? CupanginColors.heartRed
                                        : CupanginColors.textMuted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 8,
                        bottom: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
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
                            formatCompactRupiah(fish.price),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.1,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${fish.stockCount} Bettas Left',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: CupanginColors.stockOrange,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: CupanginColors.starGold,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${fish.sellerRating}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: CupanginColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            '(${fish.reviewCount})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: CupanginColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      fish.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: CupanginColors.textPrimary,
                        letterSpacing: -0.2,
                        height: 1.25,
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

class CupanginFloatingCartBar extends StatelessWidget {
  final int itemCount;
  final int totalAmount;
  final VoidCallback onTap;

  const CupanginFloatingCartBar({
    super.key,
    required this.itemCount,
    required this.totalAmount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (itemCount <= 0) return const SizedBox.shrink();

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: CupanginPressable(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 54),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  CupanginColors.promoBlueStart,
                  CupanginColors.promoBlueEnd,
                ],
              ),
              borderRadius: BorderRadius.circular(CupanginRadius.pill),
              boxShadow: [
                BoxShadow(
                  color: CupanginColors.brandBlue.withValues(alpha: 0.32),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                const Flexible(
                  child: Text(
                    'View your cart',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(CupanginRadius.pill),
                  ),
                  child: Text(
                    '${itemCount}x',
                    style: const TextStyle(
                      color: CupanginColors.brandBlue,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    formatRupiah(totalAmount),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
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

class CupanginLightTopBar extends StatelessWidget {
  final String title;
  final VoidCallback onBack;
  final IconData? trailingIcon;
  final String? trailingLabel;
  final VoidCallback? onTrailingTap;
  final ValueChanged<BuildContext>? onTrailingTapWithContext;

  const CupanginLightTopBar({
    super.key,
    required this.title,
    required this.onBack,
    this.trailingIcon,
    this.trailingLabel,
    this.onTrailingTap,
    this.onTrailingTapWithContext,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: CupanginColors.pageBg,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Row(
        children: [
          CupanginCircleIconButton(
            icon: Icons.arrow_back_rounded,
            semanticLabel: 'Go back',
            onTap: onBack,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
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
          ),
          const SizedBox(width: 12),
          if (trailingIcon != null && onTrailingTap != null)
            Builder(
              builder: (trailingCtx) => CupanginCircleIconButton(
                icon: trailingIcon!,
                semanticLabel: trailingLabel ?? 'More options',
                onTap: () => onTrailingTapWithContext != null
                    ? onTrailingTapWithContext!(trailingCtx)
                    : onTrailingTap!(),
              ),
            )
          else
            const SizedBox(width: 44, height: 44),
        ],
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