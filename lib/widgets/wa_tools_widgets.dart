import 'package:flutter/material.dart';
import 'package:tapni_app/utils/app_fonts.dart';
import 'package:tapni_app/utils/app_motion.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';

TextStyle _waText(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = WaUi.primaryText,
}) => AppFonts.textStyle(
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: AppFonts.isUrdu ? 1.55 : 1.3,
  letterSpacing: 0,
);

class WaToolsHeader extends StatelessWidget {
  final String title;
  final List<Widget>? actions;

  const WaToolsHeader({super.key, required this.title, this.actions});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
      child: SizedBox(
        height: 56,
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Text(title, style: _waText(22, color: Colors.black)),
              ),
            ),
            if (actions != null) ...actions!,
          ],
        ),
      ),
    );
  }
}

class WaSectionHeader extends StatelessWidget {
  final String title;

  const WaSectionHeader(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
      child: Text(title, style: _waText(16, weight: FontWeight.w500)),
    );
  }
}

class WaToolsListTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool showBadge;
  final Color? titleColor;
  final Widget? trailing;

  const WaToolsListTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.showBadge = false,
    this.titleColor,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.fromLTRB(28, 11, 16, 11),
      child: Row(
        children: [
          Icon(icon, size: 24, color: titleColor ?? const Color(0xFF54565A)),
          const SizedBox(width: 28),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: _waText(16, color: titleColor ?? WaUi.primaryText),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: _waText(14, color: const Color(0xFF5E6064)),
                ),
              ],
            ),
          ),
          if (showBadge)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: WaUi.buttonDark,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          if (trailing != null)
            Padding(padding: const EdgeInsets.only(left: 8), child: trailing!),
        ],
      ),
    );

    return AppAppear(
      child: Material(
        color: WaUi.toolsScaffold,
        child: onTap == null ? content : InkWell(onTap: onTap, child: content),
      ),
    );
  }
}

class WaToolsDivider extends StatelessWidget {
  const WaToolsDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Divider(height: 1, thickness: 1, color: Color(0xFFE9E9EC)),
    );
  }
}

class WaHowToRow extends StatelessWidget {
  final List<Widget> cards;

  const WaHowToRow({super.key, required this.cards});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < cards.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              cards[i],
            ],
          ],
        ),
      ),
    );
  }
}

class WaHowToCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool dark;
  final VoidCallback onTap;

  const WaHowToCard({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.dark = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 148,
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFE5E5EA)),
        ),
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 84,
                color: dark ? WaUi.buttonDark : const Color(0xFFF2F2F7),
                child: Icon(
                  icon,
                  size: 38,
                  color: dark ? Colors.white : WaUi.primaryText,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 10, 12),
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: _waText(14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class WaForYouCard extends StatelessWidget {
  final String title;
  final String description;
  final String buttonLabel;
  final VoidCallback onTap;
  final VoidCallback? onDismiss;

  const WaForYouCard({
    super.key,
    required this.title,
    required this.description,
    required this.buttonLabel,
    required this.onTap,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: WaUi.surface,
          borderRadius: BorderRadius.circular(WaUi.radiusLg),
          border: Border.all(color: const Color(0xFFE5E5EA)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F2F7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.campaign_outlined,
                    color: WaUi.primaryText,
                    size: 24,
                  ),
                ),
                const Spacer(),
                if (onDismiss != null)
                  GestureDetector(
                    onTap: onDismiss,
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(
                        Icons.close,
                        size: 20,
                        color: Color(0xFF8E8E93),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(title, style: WaUi.promoTitle),
            const SizedBox(height: 6),
            Text(
              description,
              style: WaUi.promoBody.copyWith(color: const Color(0xFF8E8E93)),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: onTap,
                style: TextButton.styleFrom(
                  backgroundColor: WaUi.buttonDark,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(WaUi.radiusPill),
                  ),
                  elevation: 0,
                ),
                child: Text(buttonLabel, style: WaUi.promoButton),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WaBottomNavItem extends StatelessWidget {
  final IconData icon;
  final IconData? selectedIcon;
  final String? label;
  final bool selected;
  final VoidCallback onTap;
  final int? badgeCount;
  final bool showDot;

  const WaBottomNavItem({
    super.key,
    required this.icon,
    this.selectedIcon,
    this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount,
    this.showDot = false,
  });

  @override
  Widget build(BuildContext context) {
    final splash = WaUi.navGreen.withValues(alpha: 0.14);
    final highlight = WaUi.navGreen.withValues(alpha: 0.08);
    final color = selected ? WaUi.navGreen : WaUi.navInactive;
    final showLabel = label != null && label!.isNotEmpty;

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          mouseCursor: SystemMouseCursors.click,
          splashColor: splash,
          highlightColor: highlight,
          overlayColor: WidgetStatePropertyAll(splash),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Icon(
                    selected ? (selectedIcon ?? icon) : icon,
                    size: 26,
                    color: color,
                  ),
                  if (badgeCount != null && badgeCount! > 0)
                    Positioned(
                      right: -10,
                      top: -6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: const BoxDecoration(
                          color: WaUi.accent,
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                        constraints: const BoxConstraints(minWidth: 18),
                        child: Text(
                          badgeCount! > 99 ? '99+' : '$badgeCount',
                          textAlign: TextAlign.center,
                          style: WaUi.label.copyWith(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                  else if (showDot)
                    Positioned(
                      right: -4,
                      top: -2,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: WaUi.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              if (showLabel) ...[
                const SizedBox(height: 4),
                Text(
                  label!,
                  style: selected ? WaUi.navLabelActive : WaUi.navLabel,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
