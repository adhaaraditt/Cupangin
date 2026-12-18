import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/cupangin_theme.dart';
import 'cupangin_motion.dart';
import 'cupangin_widgets.dart';

Future<T?> showCupanginPopup<T>({
  required BuildContext context,
  required String title,
  required String message,
  BuildContext? anchorContext,
  IconData? icon,
  Color? iconColor,
  Color? iconBackground,
  Widget? content,
  String primaryLabel = 'Got it',
  VoidCallback? onPrimary,
  bool isPrimaryDestructive = false,
  String? secondaryLabel,
  VoidCallback? onSecondary,
}) {
  Alignment originAlignment = Alignment.center;
  if (anchorContext != null) {
    final box = anchorContext.findRenderObject() as RenderBox?;
    final size = MediaQuery.of(context).size;
    if (box != null && box.hasSize && size.width > 0 && size.height > 0) {
      final center = box.localToGlobal(box.size.center(Offset.zero));
      originAlignment = Alignment(
        ((center.dx / size.width) * 2 - 1).clamp(-0.9, 0.9),
        ((center.dy / size.height) * 2 - 1).clamp(-0.9, 0.9),
      );
    }
  }

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss pop-up',
    barrierColor: Colors.black.withValues(alpha: 0.42),
    transitionDuration: CupanginMotion.normal,
    pageBuilder: (dialogContext, _, _) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(CupanginRadius.xl),
              elevation: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(CupanginRadius.xl),
                  border: Border.all(color: CupanginColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.14),
                      blurRadius: 30,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (icon != null)
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: iconBackground ??
                                  CupanginColors.brandBlueTint,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Icon(
                              icon,
                              size: 23,
                              color: iconColor ?? CupanginColors.brandBlue,
                            ),
                          ),
                        const Spacer(),
                        CupanginCircleIconButton(
                          icon: Icons.close_rounded,
                          size: 36,
                          iconSize: 18,
                          semanticLabel: 'Close pop-up',
                          onTap: () => Navigator.of(dialogContext).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: CupanginTheme.displayFontFamily,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: CupanginColors.textPrimary,
                        letterSpacing: -0.4,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      message,
                      style: const TextStyle(
                        fontSize: 14,
                        color: CupanginColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                    if (content != null) ...[
                      const SizedBox(height: 16),
                      content,
                    ],
                    const SizedBox(height: 22),
                    if (secondaryLabel != null)
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.of(dialogContext).pop();
                                onSecondary?.call();
                              },
                              child: Text(secondaryLabel),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.of(dialogContext).pop();
                                onPrimary?.call();
                              },
                              style: isPrimaryDestructive
                                  ? ElevatedButton.styleFrom(
                                      backgroundColor:
                                          CupanginColors.destructive,
                                      foregroundColor: Colors.white,
                                    )
                                  : null,
                              child: Text(primaryLabel),
                            ),
                          ),
                        ],
                      )
                    else
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(dialogContext).pop();
                          onPrimary?.call();
                        },
                        style: isPrimaryDestructive
                            ? ElevatedButton.styleFrom(
                                backgroundColor: CupanginColors.destructive,
                                foregroundColor: Colors.white,
                              )
                            : null,
                        child: Text(primaryLabel),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, _, child) {
      final reduceMotion = MediaQuery.of(context).disableAnimations;
      if (reduceMotion) return child;
      final curved = CurvedAnimation(
        parent: animation,
        curve: CupanginMotion.easeOut,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          alignment: originAlignment,
          scale: Tween<double>(begin: 0.88, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

Future<T?> showCupanginSheetPopup<T>({
  required BuildContext context,
  required String title,
  String? subtitle,
  required Widget Function(BuildContext sheetContext) builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    barrierColor: Colors.black.withValues(alpha: 0.38),
    sheetAnimationStyle: const AnimationStyle(
      duration: CupanginMotion.medium,
      reverseDuration: CupanginMotion.fast,
      curve: CupanginMotion.easeOut,
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            MediaQuery.of(sheetContext).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: CupanginColors.border,
                      borderRadius: BorderRadius.circular(CupanginRadius.pill),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontFamily: CupanginTheme.displayFontFamily,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: CupanginColors.textPrimary,
                              letterSpacing: -0.4,
                            ),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              subtitle,
                              style: const TextStyle(
                                fontSize: 13.5,
                                color: CupanginColors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    CupanginCircleIconButton(
                      icon: Icons.close_rounded,
                      size: 38,
                      iconSize: 19,
                      semanticLabel: 'Close sheet',
                      onTap: () => Navigator.of(sheetContext).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                builder(sheetContext),
              ],
            ),
          ),
        ),
      );
    },
  );
}

OverlayEntry? _activeToastEntry;
Timer? _activeToastTimer;

void showCupanginToastPopup(
  BuildContext context, {
  required String message,
  IconData icon = Icons.check_circle_rounded,
  Color iconColor = CupanginColors.brandBlue,
  Duration duration = const Duration(milliseconds: 1700),
}) {
  _activeToastTimer?.cancel();
  _activeToastEntry?.remove();
  _activeToastEntry = null;

  final overlay = Overlay.maybeOf(context);
  if (overlay == null) return;

  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (overlayContext) => _FloatingTopPillToast(
      message: message,
      icon: icon,
      iconColor: iconColor,
      onDismiss: () {
        if (_activeToastEntry == entry) {
          _activeToastTimer?.cancel();
          entry.remove();
          _activeToastEntry = null;
        }
      },
    ),
  );

  _activeToastEntry = entry;
  overlay.insert(entry);
  _activeToastTimer = Timer(duration, () {
    if (_activeToastEntry == entry) {
      entry.remove();
      _activeToastEntry = null;
    }
  });
}

class _FloatingTopPillToast extends StatefulWidget {
  final String message;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onDismiss;

  const _FloatingTopPillToast({
    required this.message,
    required this.icon,
    required this.iconColor,
    required this.onDismiss,
  });

  @override
  State<_FloatingTopPillToast> createState() => _FloatingTopPillToastState();
}

class _FloatingTopPillToastState extends State<_FloatingTopPillToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: CupanginMotion.normal,
    )..forward();
    _slide = Tween<Offset>(
      begin: const Offset(0, -0.45),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: CupanginMotion.easeOut),
    );
    _fade = CurvedAnimation(parent: _controller, curve: CupanginMotion.easeOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top + 10;

    return Positioned(
      top: topInset,
      left: 20,
      right: 20,
      child: Center(
        child: FadeTransition(
          opacity: _fade,
          child: SlideTransition(
            position: _slide,
            child: GestureDetector(
              onTap: widget.onDismiss,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 340),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: CupanginColors.obsidian,
                    borderRadius: BorderRadius.circular(CupanginRadius.pill),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.18),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(widget.icon, size: 18, color: widget.iconColor),
                      const SizedBox(width: 9),
                      Flexible(
                        child: Text(
                          widget.message,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}