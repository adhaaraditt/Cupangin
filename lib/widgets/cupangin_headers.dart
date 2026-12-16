import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/cupangin_theme.dart';
import 'cupangin_widgets.dart';

class CupanginHeaderActionCircle extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String semanticLabel;
  final bool showUnreadDot;
  final Color? backgroundColor;
  final Color? iconColor;
  final bool elevated;

  const CupanginHeaderActionCircle({
    super.key,
    required this.icon,
    required this.onTap,
    required this.semanticLabel,
    this.showUnreadDot = false,
    this.backgroundColor,
    this.iconColor,
    this.elevated = false,
  });

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ??
        (elevated ? Colors.white : CupanginColors.surfaceSubtle);

    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: bg,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: elevated
                    ? CupanginColors.border
                    : (backgroundColor != null
                        ? Colors.transparent
                        : CupanginColors.borderSubtle),
                width: 1,
              ),
              boxShadow: elevated
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 12,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  icon,
                  size: 21,
                  color: iconColor ?? CupanginColors.textPrimary,
                ),
                if (showUnreadDot)
                  Positioned(
                    top: 10,
                    right: 11,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: CupanginColors.brandBlue,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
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

class CupanginHomeHeader extends StatelessWidget {
  final String userName;
  final String userInitial;
  final VoidCallback onBrandTap;
  final VoidCallback onGridTap;
  final VoidCallback onNotificationTap;
  final VoidCallback onAvatarTap;

  const CupanginHomeHeader({
    super.key,
    required this.userName,
    required this.userInitial,
    required this.onBrandTap,
    required this.onGridTap,
    required this.onNotificationTap,
    required this.onAvatarTap,
  });

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning,';
    if (hour < 17) return 'Good Afternoon,';
    return 'Good Evening,';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Semantics(
                button: true,
                label: 'About Cupangin',
                child: Material(
                  color: CupanginColors.brandBlueTint,
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: onBrandTap,
                    customBorder: const CircleBorder(),
                    child: const SizedBox(
                      width: 48,
                      height: 48,
                      child: Center(
                        child: CupanginSymbolMark(
                          size: 22,
                          color: CupanginColors.brandBlue,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              CupanginHeaderActionCircle(
                icon: Icons.grid_view_rounded,
                semanticLabel: 'Open Explore',
                onTap: onGridTap,
              ),
              const SizedBox(width: 8),
              CupanginHeaderActionCircle(
                icon: Icons.notifications_none_rounded,
                semanticLabel: 'Notifications',
                showUnreadDot: true,
                onTap: onNotificationTap,
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: 'Open profile',
                child: GestureDetector(
                  onTap: onAvatarTap,
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: CupanginColors.obsidian,
                      border: Border.all(
                        color: CupanginColors.border,
                        width: 1.5,
                      ),
                      image: const DecorationImage(
                        image: AssetImage('assets/img/login.jpg'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _greeting,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: CupanginColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            userName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: CupanginTheme.displayFontFamily,
              fontSize: 25,
              fontWeight: FontWeight.w700,
              color: CupanginColors.textPrimary,
              letterSpacing: -0.5,
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }
}

class CupanginSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final IconData primaryActionIcon;
  final String primaryActionLabel;
  final VoidCallback onPrimaryAction;
  final IconData? secondaryActionIcon;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;
  final bool secondaryShowDot;
  final Widget? bottomChild;

  const CupanginSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    required this.primaryActionIcon,
    required this.primaryActionLabel,
    required this.onPrimaryAction,
    this.secondaryActionIcon,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.secondaryShowDot = false,
    this.bottomChild,
  });

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        decoration: const BoxDecoration(
          color: CupanginColors.obsidian,
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(28),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              bottomChild != null ? 18 : 20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (onBack != null) ...[
                      CupanginHeaderActionCircle(
                        icon: Icons.arrow_back_rounded,
                        semanticLabel: 'Go back',
                        backgroundColor: CupanginColors.obsidianElevated,
                        iconColor: Colors.white,
                        onTap: onBack!,
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: CupanginTheme.displayFontFamily,
                              fontSize: 27,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: -0.6,
                              height: 1.15,
                            ),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: 3),
                            Text(
                              subtitle!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: CupanginColors.textOnDarkMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (secondaryActionIcon != null &&
                        onSecondaryAction != null) ...[
                      CupanginHeaderActionCircle(
                        icon: secondaryActionIcon!,
                        semanticLabel: secondaryActionLabel ?? 'Action',
                        backgroundColor: Colors.white,
                        iconColor: CupanginColors.obsidian,
                        showUnreadDot: secondaryShowDot,
                        onTap: onSecondaryAction!,
                      ),
                      const SizedBox(width: 8),
                    ],
                    CupanginHeaderActionCircle(
                      icon: primaryActionIcon,
                      semanticLabel: primaryActionLabel,
                      backgroundColor: Colors.white,
                      iconColor: CupanginColors.obsidian,
                      onTap: onPrimaryAction,
                    ),
                  ],
                ),
                if (bottomChild != null) ...[
                  const SizedBox(height: 16),
                  bottomChild!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CupanginFilterPillTray extends StatelessWidget {
  final List<String> items;
  final String selectedItem;
  final ValueChanged<String> onSelected;
  final bool dark;

  const CupanginFilterPillTray({
    super.key,
    required this.items,
    required this.selectedItem,
    required this.onSelected,
    this.dark = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: dark
            ? CupanginColors.obsidianElevated
            : CupanginColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(CupanginRadius.pill),
        border: Border.all(
          color: dark
              ? CupanginColors.obsidianBorder
              : CupanginColors.borderSubtle,
        ),
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 4),
        itemBuilder: (context, index) {
          final label = items[index];
          final isSelected = label == selectedItem;
          return Semantics(
            button: true,
            selected: isSelected,
            label: label,
            child: Material(
              color: isSelected ? CupanginColors.brandBlue : Colors.transparent,
              shape: const StadiumBorder(),
              child: InkWell(
                onTap: () => onSelected(label),
                customBorder: const StadiumBorder(),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(CupanginRadius.pill),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? Colors.white
                          : (dark
                              ? CupanginColors.textOnDarkMuted
                              : CupanginColors.textSecondary),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class CupanginDetailHeader extends StatelessWidget {
  final String title;
  final VoidCallback onBack;
  final IconData trailingIcon;
  final String trailingLabel;
  final VoidCallback? onTrailingTap;
  final bool showDivider;

  const CupanginDetailHeader({
    super.key,
    required this.title,
    required this.onBack,
    this.trailingIcon = Icons.more_vert_rounded,
    this.trailingLabel = 'More options',
    this.onTrailingTap,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: showDivider
            ? const Border(
                bottom: BorderSide(
                  color: CupanginColors.borderSubtle,
                  width: 1,
                ),
              )
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Row(
          children: [
            CupanginHeaderActionCircle(
              icon: Icons.arrow_back_rounded,
              semanticLabel: 'Go back',
              elevated: true,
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
            if (onTrailingTap != null)
              CupanginHeaderActionCircle(
                icon: trailingIcon,
                semanticLabel: trailingLabel,
                elevated: true,
                onTap: onTrailingTap!,
              )
            else
              const SizedBox(width: 48, height: 48),
          ],
        ),
      ),
    );
  }
}
