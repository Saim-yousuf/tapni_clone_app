import 'package:flutter/material.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/auth_ui.dart';

/// Shared chrome for Tools / Accounts / modal redesigns.
class BarqodyChrome {
  BarqodyChrome._();

  static const Color scaffold = Colors.white;
  static const Color circleBtn = Color(0xFFF2F2F7);
  static const Color searchBg = Color(0xFFF2F2F7);
  static const Color secondaryText = Color(0xFF8E8E93);
  static const Color bodyText = Color(0xFF707070);
  static const Color divider = Color(0xFFE8E8E8);
  static const Color fieldFill = Color(0xFFF2F2F7);
  static const Color star = Color(0xFFFFCC00);
  static const double sheetRadius = 32;
  static const double modalRadius = 28;
  static const double sidePad = 20;

  /// Gap below [BarqodyTitleBar] before page content (same on every screen).
  static const double titleContentGap = 24;
}

class BarqodyTitleBar extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final VoidCallback? onBack;

  /// When true (default), applies the canonical 16px side inset.
  /// Set false when a parent already pads horizontally to **16** so the back
  /// button is not double-inset (~32).
  final bool padHorizontal;

  /// When false, reserves no back control (centered title for tab shells).
  final bool showBack;

  const BarqodyTitleBar({
    super.key,
    required this.title,
    this.trailing,
    this.onBack,
    this.padHorizontal = true,
    this.showBack = true,
  });

  @override
  Widget build(BuildContext context) {
    final side = padHorizontal ? 16.0 : 0.0;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        side,
        6,
        side,
        BarqodyChrome.titleContentGap,
      ),
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            if (showBack)
              CircleBackButton(onTap: onBack)
            else
              const SizedBox(width: 40),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: WaUi.toolsTitleOf(
                  size: 20,
                  weight: FontWeight.w700,
                  color: Colors.black,
                  height: 1.1,
                ),
              ),
            ),
            trailing ?? const SizedBox(width: 40),
          ],
        ),
      ),
    );
  }
}

/// Puts [child] strictly below the drag handle (never beside/overlay it).
/// Use for close buttons, title rows, and all sheet chrome after the handle.
class SheetHandleThen extends StatelessWidget {
  final Widget child;
  final bool showHandle;
  final double topGap;
  final double afterHandleGap;

  const SheetHandleThen({
    super.key,
    required this.child,
    this.showHandle = true,
    this.topGap = 10,
    this.afterHandleGap = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showHandle) ...[
          SizedBox(height: topGap),
          const SheetDragHandle(),
          SizedBox(height: afterHandleGap),
        ],
        child,
      ],
    );
  }
}

/// Standard sheet top: [SheetDragHandle] then [BarqodyTitleBar] (OTP back).
/// Use on every titled bottom sheet. Close/back always start after the handle.
class SheetHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final VoidCallback? onBack;
  final bool showHandle;

  /// See [BarqodyTitleBar.padHorizontal]. Use false when the sheet body already
  /// applies a **16** horizontal pad around this header.
  final bool padHorizontal;

  const SheetHeader({
    super.key,
    required this.title,
    this.trailing,
    this.onBack,
    this.showHandle = true,
    this.padHorizontal = true,
  });

  @override
  Widget build(BuildContext context) {
    return SheetHandleThen(
      showHandle: showHandle,
      afterHandleGap: 8,
      child: BarqodyTitleBar(
        title: title,
        trailing: trailing,
        padHorizontal: padHorizontal,
        onBack: onBack ?? () => Navigator.of(context).maybePop(),
      ),
    );
  }
}

class CircleAssetButton extends StatelessWidget {
  final String asset;
  final VoidCallback? onTap;
  final double iconSize;
  final Widget? child;
  final bool badge;
  final int count;

  const CircleAssetButton({
    super.key,
    required this.asset,
    this.onTap,
    this.iconSize = 16,
    this.child,
    this.badge = false,
    this.count = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: BarqodyChrome.circleBtn,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Stack(
            alignment: Alignment.center,
            children: [
              child ??
                  Image.asset(
                    asset,
                    width: iconSize,
                    height: iconSize,
                    filterQuality: FilterQuality.medium,
                    errorBuilder: (_, _, _) => Icon(
                      Icons.circle_outlined,
                      size: iconSize,
                      color: Colors.black,
                    ),
                  ),
              if (count > 0)
                Positioned(
                  top: 2,
                  right: 2,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 17),
                    height: 17,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: Text(
                      count > 99 ? '99+' : '$count',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        height: 1,
                      ),
                    ),
                  ),
                ),
              if (badge)
                const Positioned(
                  top: 7,
                  right: 7,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.black,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox(width: 7, height: 7),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Alias of [AuthBackButton] (OTP / Verify) for Barqody chrome call sites.
class CircleBackButton extends StatelessWidget {
  final VoidCallback? onTap;
  final Color? color;
  final Color? iconColor;

  const CircleBackButton({super.key, this.onTap, this.color, this.iconColor});

  @override
  Widget build(BuildContext context) {
    return AuthBackButton(
      onPressed: onTap,
      backgroundColor: color,
      iconColor: iconColor,
    );
  }
}

class CircleCloseButton extends StatelessWidget {
  final VoidCallback? onTap;

  const CircleCloseButton({super.key, this.onTap});

  static const asset = 'assets/images/png/cross-icon.png';

  @override
  Widget build(BuildContext context) {
    // Match [AuthBackButton] / [CircleBackButton] hit size (40×40).
    // Always use [asset] for close/cross — never Icons.close.
    return Material(
      color: BarqodyChrome.circleBtn,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap ?? () => Navigator.of(context).maybePop(),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Center(
            child: Image.asset(
              asset,
              width: 22,
              height: 22,
              color: Colors.black,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.close,
                size: 22,
                color: Colors.black,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Canonical bottom-sheet grabber — 40×4, `#D1D1D6`, centered.
/// Use this everywhere (never ad-hoc Containers).
class SheetDragHandle extends StatelessWidget {
  const SheetDragHandle({super.key});

  static const double width = 80;
  static const double height = 4;
  static const Color color = Color(0xFFD1D1D6);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(height / 2),
        ),
      ),
    );
  }
}

/// App-wide pill CTA — same height / type as login Continue
/// ([AuthUi.buttonHeight] 54, label 16 / w700).
class PillButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool filled;
  final bool enabled;
  final bool loading;

  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.filled = true,
    this.enabled = true,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final m = AuthScale.of(context);
    final h = m.buttonH;
    final canTap = enabled && !loading;
    final labelStyle = WaUi.body.copyWith(
      fontSize: m.s(AuthUi.buttonLabelSize),
      fontWeight: FontWeight.w700,
      color: filled ? Colors.white : Colors.black,
      height: 1,
    );
    final spinner = SizedBox(
      width: m.s(22),
      height: m.s(22),
      child: CircularProgressIndicator(
        strokeWidth: 2.2,
        color: filled ? Colors.white : Colors.black,
      ),
    );

    // Override theme fixedSize (54) so AuthScale.buttonH never conflicts
    // (e.g. 59.5 min vs 54 max → non-normalized constraints).
    final size = Size(double.infinity, h);

    if (filled) {
      return Container(
        width: double.infinity,
        height: h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(h / 2),
          boxShadow: AuthUi.primaryButtonShadow(m),
        ),
        child: ElevatedButton(
          onPressed: canTap ? onPressed : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            disabledBackgroundColor: loading
                ? Colors.black
                : Colors.black.withValues(alpha: 0.35),
            disabledForegroundColor: Colors.white70,
            elevation: 0,
            shadowColor: Colors.transparent,
            shape: const StadiumBorder(),
            minimumSize: size,
            maximumSize: size,
            fixedSize: size,
            padding: EdgeInsets.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: loading ? spinner : Text(label, style: labelStyle),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      height: h,
      child: OutlinedButton(
        onPressed: canTap ? onPressed : null,
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.black,
          disabledForegroundColor: Colors.black.withValues(alpha: 0.35),
          side: BorderSide(
            color: Colors.black.withValues(alpha: canTap || loading ? 1 : 0.35),
            width: AuthUi.outlineBorderWidth,
          ),
          shape: const StadiumBorder(),
          minimumSize: size,
          maximumSize: size,
          fixedSize: size,
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: loading ? spinner : Text(label, style: labelStyle),
      ),
    );
  }
}

class AssetIcon extends StatelessWidget {
  final String asset;
  final double size;
  final Color? color;

  const AssetIcon(
    this.asset, {
    super.key,
    this.size = 24,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      width: size,
      height: size,
      color: color,
      errorBuilder: (_, __, ___) => Icon(
        Icons.image_outlined,
        size: size,
        color: color ?? Colors.black,
      ),
    );
  }
}

/// Soft branded stand-in when a profile has no cover photo.
/// Flat neutral field only — logo stays in the header.
class ProfileCoverPlaceholder extends StatelessWidget {
  const ProfileCoverPlaceholder({super.key, this.height});

  final double? height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height ?? double.infinity,
      child: ColoredBox(
        color: const Color(0xFFEEF2F5),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: 0.35),
                Colors.transparent,
                Colors.black.withValues(alpha: 0.03),
              ],
              stops: const [0.0, 0.4, 1.0],
            ),
          ),
        ),
      ),
    );
  }
}
