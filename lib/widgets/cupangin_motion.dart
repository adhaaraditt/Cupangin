import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import '../theme/cupangin_theme.dart';

abstract final class CupanginMotion {
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 240);
  static const Duration medium = Duration(milliseconds: 280);
  static const Duration staggerStep = Duration(milliseconds: 50);

  static const Curve easeOut = Curves.easeOutCubic;
  static const Curve easeOutSnappy = Curves.easeOutQuart;
  static const double pressScale = 0.96;

  static const SpringDescription springBack = SpringDescription(
    mass: 1.0,
    stiffness: 460.0,
    damping: 22.0,
  );
}

PageRouteBuilder<T> cupanginPageRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: CupanginMotion.medium,
    reverseTransitionDuration: CupanginMotion.fast,
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (context, animation, _, child) {
      if (MediaQuery.of(context).disableAnimations) return child;
      final curved = CurvedAnimation(
        parent: animation,
        curve: CupanginMotion.easeOut,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.04, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class CupanginPressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final HitTestBehavior behavior;
  final BorderRadius? focusBorderRadius;

  const CupanginPressable({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = CupanginMotion.pressScale,
    this.behavior = HitTestBehavior.translucent,
    this.focusBorderRadius,
  });

  @override
  State<CupanginPressable> createState() => _CupanginPressableState();
}

class _CupanginPressableState extends State<CupanginPressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController.unbounded(vsync: this, value: 1.0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _animateDown() {
    if (MediaQuery.of(context).disableAnimations) return;
    _controller.animateTo(
      widget.pressedScale,
      duration: const Duration(milliseconds: 90),
      curve: CupanginMotion.easeOut,
    );
  }

  void _springBack() {
    if (MediaQuery.of(context).disableAnimations) {
      _controller.value = 1.0;
      return;
    }
    final simulation = SpringSimulation(
      CupanginMotion.springBack,
      _controller.value,
      1.0,
      0.0,
    );
    _controller.animateWith(simulation);
  }

  void _handleKeyboardActivate() {
    if (widget.onTap == null) return;
    _animateDown();
    _springBack();
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final focusRadius =
        widget.focusBorderRadius ?? BorderRadius.circular(CupanginRadius.md);

    return FocusableActionDetector(
      enabled: enabled,
      mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
      },
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            _handleKeyboardActivate();
            return null;
          },
        ),
      },
      onShowFocusHighlight: (focused) {
        if (_isFocused != focused) {
          setState(() => _isFocused = focused);
        }
      },
      child: GestureDetector(
        behavior: widget.behavior,
        onTapDown: enabled ? (_) => _animateDown() : null,
        onTapUp: enabled ? (_) => _springBack() : null,
        onTapCancel: enabled ? _springBack : null,
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) => Transform.scale(
            scale: _controller.value.clamp(0.90, 1.04),
            child: child,
          ),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: _isFocused
                ? BoxDecoration(
                    borderRadius: focusRadius,
                    border: Border.all(
                      color: CupanginColors.brandBlue,
                      width: 2.5,
                    ),
                  )
                : const BoxDecoration(),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class CupanginStaggeredItem extends StatefulWidget {
  final int index;
  final Widget child;
  final Offset beginOffset;

  const CupanginStaggeredItem({
    super.key,
    required this.index,
    required this.child,
    this.beginOffset = const Offset(0, 0.06),
  });

  @override
  State<CupanginStaggeredItem> createState() => _CupanginStaggeredItemState();
}

class _CupanginStaggeredItemState extends State<CupanginStaggeredItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: CupanginMotion.easeOut,
    );
    _opacity = curved;
    _slide = Tween<Offset>(
      begin: widget.beginOffset,
      end: Offset.zero,
    ).animate(curved);

    final delayMs = (widget.index.clamp(0, 8)) *
        CupanginMotion.staggerStep.inMilliseconds;
    if (delayMs == 0) {
      _controller.forward();
    } else {
      _delayTimer = Timer(Duration(milliseconds: delayMs), () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) {
      return widget.child;
    }
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: widget.child,
      ),
    );
  }
}

class CupanginMenuOption {
  final String label;
  final String? subtitle;
  final IconData icon;
  final bool selected;
  final bool destructive;
  final VoidCallback onTap;

  const CupanginMenuOption({
    required this.label,
    required this.icon,
    required this.onTap,
    this.subtitle,
    this.selected = false,
    this.destructive = false,
  });
}

Future<void> showCupanginAnchoredMenu({
  required BuildContext anchorContext,
  String? title,
  required List<CupanginMenuOption> options,
  Widget? customBody, 
  double width = 236,
}) {
  final overlay = Overlay.of(anchorContext).context.findRenderObject() as RenderBox?;
  final box = anchorContext.findRenderObject() as RenderBox?;
  final media = MediaQuery.of(anchorContext);
  final screenSize = overlay?.size ?? media.size;

  Rect anchorRect = Rect.fromCenter(
    center: Offset(screenSize.width / 2, screenSize.height / 3),
    width: 44,
    height: 44,
  );
  if (box != null && box.hasSize && overlay != null) {
    final topLeft = box.localToGlobal(Offset.zero, ancestor: overlay);
    anchorRect = topLeft & box.size;
  }

  final menuWidth = width.clamp(190.0, screenSize.width - 32);
  final openFromRight = anchorRect.center.dx > screenSize.width / 2;
  final openUpwards = anchorRect.bottom + 240 > screenSize.height - media.padding.bottom;

  double left = openFromRight ? anchorRect.right - menuWidth : anchorRect.left;
  left = left.clamp(16.0, screenSize.width - menuWidth - 16.0);

  final top = openUpwards
      ? null
      : (anchorRect.bottom + 8).clamp(
          media.padding.top + 8,
          screenSize.height - 160,
        );
  final bottom = openUpwards
      ? (screenSize.height - anchorRect.top + 8).clamp(
          media.padding.bottom + 12,
          screenSize.height - 160,
        )
      : null;

  final originAlignment = Alignment(
    openFromRight ? 0.85 : -0.85,
    openUpwards ? 1.0 : -1.0,
  );

  return showGeneralDialog<void>(
    context: anchorContext,
    barrierDismissible: true,
    barrierLabel: 'Dismiss menu',
    barrierColor: Colors.black.withValues(alpha: 0.16),
    transitionDuration: CupanginMotion.normal,
    pageBuilder: (dialogContext, _, _) {
      return Stack(
        children: [
          Positioned(
            left: left,
            top: top,
            bottom: bottom,
            width: menuWidth,
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: CupanginColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.14),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (title != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontFamily: CupanginTheme.displayFontFamily,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: CupanginColors.textSecondary,
                          ),
                        ),
                      ),
                    if (customBody != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
                        child: customBody,
                      ),
                    ...options.map((opt) {
                      final color = opt.destructive
                          ? CupanginColors.destructive
                          : opt.selected
                              ? CupanginColors.brandBlue
                              : CupanginColors.textPrimary;
                      return InkWell(
                        onTap: () {
                          Navigator.of(dialogContext).pop();
                          opt.onTap();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          color: opt.selected
                              ? CupanginColors.brandBlueTint.withValues(
                                  alpha: 0.65,
                                )
                              : Colors.transparent,
                          child: Row(
                            children: [
                              Icon(opt.icon, size: 18, color: color),
                              const SizedBox(width: 11),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      opt.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: opt.selected
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                        color: color,
                                      ),
                                    ),
                                    if (opt.subtitle != null)
                                      Text(
                                        opt.subtitle!,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: CupanginColors.textMuted,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (opt.selected)
                                const Icon(
                                  Icons.check_rounded,
                                  size: 17,
                                  color: CupanginColors.brandBlue,
                                ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    },
    transitionBuilder: (context, animation, _, child) {
      if (MediaQuery.of(context).disableAnimations) return child;
      final curved = CurvedAnimation(
        parent: animation,
        curve: CupanginMotion.easeOut,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          alignment: originAlignment,
          scale: Tween<double>(begin: 0.84, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}