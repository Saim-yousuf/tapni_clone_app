import 'dart:async';
import 'package:tapni_app/utils/app_ui.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/cached_app_image.dart';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/l10n/draw_localizations_ext.dart';
import 'package:tapni_app/utils/draw_catalog.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:tapni_app/utils/app_fonts.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';
import 'package:tapni_app/widgets/draw_countdown.dart';

String drawRefShortDate(DateTime dt, {bool withTime = false}) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final base = '${dt.day} ${months[dt.month - 1]}';
  if (!withTime) return base;
  final h = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
  final suffix = dt.hour >= 12 ? 'PM' : 'AM';
  return '$base, $h${dt.minute > 0 ? ':${dt.minute.toString().padLeft(2, '0')}' : ''} $suffix';
}

/// BarQody Draws PDF reference tokens (monochrome, ~14px radius).
class DrawRef {
  DrawRef._();

  static const Color page = Color(0xFFFFFFFF);
  static const Color fieldBg = Color(0xFFF3F3F4);
  static const Color fieldBorder = Color(0xFFE8E8EA);
  static const Color muted = Color(0xFF8E8E93);
  static const double radius = 14;
  static const double radiusLg = 18;
  static const double padH = 16;
  static const EdgeInsets listPadding = EdgeInsets.fromLTRB(padH, 8, padH, 16);
  static const EdgeInsets footerPadding =
      EdgeInsets.fromLTRB(padH, 8, padH, 20);
  static const EdgeInsets sheetPadding =
      EdgeInsets.fromLTRB(padH, 8, padH, 24);

  static BoxDecoration cardDecoration({Color? color}) => BoxDecoration(
        color: color ?? page,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: fieldBorder),
      );

  static TextStyle h1 = const TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    color: Colors.black,
    letterSpacing: -0.3,
  );

  static TextStyle h2 = const TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: Colors.black,
  );

  static TextStyle label = const TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: Colors.black87,
  );

  static TextStyle caption = const TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: muted,
  );

  static TextStyle body = const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: Colors.black,
    height: 1.35,
  );

  static TextStyle sheetTitle = const TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w800,
    color: Colors.black,
  );

  static TextStyle button({double size = AppUi.fontBodyLg}) => TextStyle(
        fontFamily: AppFonts.fontFamily,
        fontSize: size,
        fontWeight: FontWeight.w700,
      );

  static TextStyle stepBadge = const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: muted,
  );
}

class DrawRefAppBar extends StatelessWidget implements PreferredSizeWidget {
  const DrawRefAppBar({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
    this.stepText,
  });

  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;
  final String? stepText;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: DrawRef.page,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: Padding(
        padding: const EdgeInsets.only(left: 8),
        child: CircleBackButton(onTap: onBack ?? () => Navigator.maybePop(context)),
      ),
      title: Text(title, style: DrawRef.h2),
      centerTitle: true,
      actions: [
        if (stepText != null)
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(stepText!, style: DrawRef.stepBadge),
            ),
          )
        else if (trailing != null)
          trailing!,
      ],
    );
  }
}

class DrawRefPrimaryButton extends StatelessWidget {
  const DrawRefPrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: WaUi.primaryButtonHeight,
      child: FilledButton(
        onPressed: loading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.black26,
          disabledForegroundColor: Colors.white70,
          shape: const StadiumBorder(),
          textStyle: DrawRef.button(),
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(label),
      ),
    );
  }
}

class DrawRefOutlineButton extends StatelessWidget {
  const DrawRefOutlineButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: WaUi.primaryButtonHeight,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.black,
          side: const BorderSide(color: Colors.black, width: 1.5),
          shape: const StadiumBorder(),
          textStyle: DrawRef.button(),
        ),
        child: icon == null
            ? Text(label)
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 20),
                  const SizedBox(width: 8),
                  Text(label),
                ],
              ),
      ),
    );
  }
}

class DrawWizardStepDots extends StatelessWidget {
  const DrawWizardStepDots({
    super.key,
    required this.step,
    this.total = 3,
  });

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    if (step < 1) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(DrawRef.padH, 4, DrawRef.padH, 8),
      child: Row(
        children: [
          for (var i = 1; i <= total; i++) ...[
            if (i > 1) const SizedBox(width: 6),
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                height: 4,
                decoration: BoxDecoration(
                  color: i <= step ? Colors.black : DrawRef.fieldBg,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class DrawFormSection extends StatelessWidget {
  const DrawFormSection({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: DrawRef.h2),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle!, style: DrawRef.caption),
          ],
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class DrawDateFieldRow extends StatelessWidget {
  const DrawDateFieldRow({
    super.key,
    required this.startLabel,
    required this.endLabel,
    required this.startsAt,
    required this.endsAt,
    required this.onPickStart,
    required this.onPickEnd,
  });

  final String startLabel;
  final String endLabel;
  final DateTime startsAt;
  final DateTime endsAt;
  final VoidCallback onPickStart;
  final VoidCallback onPickEnd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _DateCard(
            label: startLabel,
            value: drawRefShortDate(startsAt, withTime: true),
            onTap: onPickStart,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _DateCard(
            label: endLabel,
            value: drawRefShortDate(endsAt, withTime: true),
            onTap: onPickEnd,
          ),
        ),
      ],
    );
  }
}

class _DateCard extends StatelessWidget {
  const _DateCard({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DrawRef.fieldBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DrawRef.radius),
        side: const BorderSide(color: DrawRef.fieldBorder),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DrawRef.radius),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: DrawRef.caption),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      value,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: DrawRef.label,
                    ),
                  ),
                  const Icon(Icons.event_outlined, size: 20, color: DrawRef.muted),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

InputDecoration drawWizardInputDecoration(String label, {String? hint}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    filled: true,
    fillColor: DrawRef.fieldBg,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(DrawRef.radius),
      borderSide: const BorderSide(color: DrawRef.fieldBorder),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(DrawRef.radius),
      borderSide: const BorderSide(color: DrawRef.fieldBorder),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(DrawRef.radius),
      borderSide: const BorderSide(color: Colors.black54, width: 1.2),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
  );
}

class DrawTypeSelectGrid extends StatelessWidget {
  const DrawTypeSelectGrid({
    super.key,
    required this.selectedId,
    required this.onSelect,
  });

  final String selectedId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 1.3,
      children: [
        for (final t in kDrawTypes)
          _TypeCell(
            selected: selectedId == t.id,
            icon: t.icon,
            label: l10n.drawTypeTitle(t.id),
            subtitle: l10n.drawTypeSubtitle(t.id),
            onTap: () => onSelect(t.id),
          ),
      ],
    );
  }
}

class _TypeCell extends StatelessWidget {
  const _TypeCell({
    required this.selected,
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : Colors.black;
    return Material(
      color: selected ? Colors.black : DrawRef.page,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DrawRef.radius),
        side: selected
            ? BorderSide.none
            : const BorderSide(color: DrawRef.fieldBorder),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DrawRef.radius),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: fg),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: fg,
                  height: 1.2,
                ),
              ),
              if (subtitle.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: selected ? Colors.white70 : DrawRef.muted,
                    height: 1.25,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class DrawCoverHeader extends StatelessWidget {
  const DrawCoverHeader({
    super.key,
    this.coverBase64,
    this.coverUrl,
    required this.onChangePhoto,
    required this.changeLabel,
  });

  final String? coverBase64;
  final String? coverUrl;
  final VoidCallback onChangePhoto;
  final String changeLabel;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(DrawRef.radiusLg),
      child: SizedBox(
        height: 200,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _image() ??
                Container(
                  color: DrawRef.fieldBg,
                  child: Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 48,
                    color: DrawRef.muted.withValues(alpha: 0.7),
                  ),
                ),
            Positioned(
              right: 12,
              bottom: 12,
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  onTap: onChangePhoto,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Text(
                      changeLabel,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget? _image() {
    if (coverBase64 != null && coverBase64!.startsWith('data:')) {
      try {
        return Image.memory(
          base64Decode(coverBase64!.split(',').last),
          fit: BoxFit.cover,
        );
      } catch (_) {}
    }
    if (coverUrl != null && coverUrl!.isNotEmpty) {
      return Image.network(coverUrl!, fit: BoxFit.cover);
    }
    return null;
  }
}

class DrawConditionToggleTile extends StatelessWidget {
  const DrawConditionToggleTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.enabled,
    required this.onChanged,
    this.onEdit,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool enabled;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        decoration: DrawRef.cardDecoration(),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          leading: Icon(icon, size: 22),
          title: Text(title, style: DrawRef.label),
          subtitle: subtitle.isNotEmpty
              ? Text(subtitle, style: DrawRef.caption)
              : null,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (onEdit != null)
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: onEdit,
                ),
              Switch.adaptive(
                value: enabled,
                onChanged: onChanged,
                activeTrackColor: Colors.black,
              ),
            ],
          ),
        ),
      ),
    );
  }

  static IconData iconForKind(String kind) {
    switch (kind) {
      case 'follow_barqody':
        return Icons.person_outline;
      case 'open_instagram':
      case 'open_tiktok':
      case 'open_facebook':
      case 'open_youtube':
      case 'open_snapchat':
        return Icons.link_rounded;
      case 'qr_scan':
        return Icons.qr_code_2_outlined;
      case 'order_booking':
      case 'minimum_bill':
        return Icons.shopping_bag_outlined;
      case 'invite_friend':
        return Icons.ios_share_rounded;
      default:
        return Icons.check_circle_outline;
    }
  }
}

class DrawAudienceSegment extends StatelessWidget {
  const DrawAudienceSegment({
    super.key,
    required this.value,
    required this.onChanged,
    required this.labels,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final List<(String id, String label)> labels;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: _pill(
              labels[i].$2,
              selected: value == labels[i].$1,
              onTap: () => onChanged(labels[i].$1),
            ),
          ),
        ],
      ],
    );
  }

  Widget _pill(String text, {required bool selected, required VoidCallback onTap}) {
    return Material(
      color: selected ? Colors.black : DrawRef.page,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: selected
            ? BorderSide.none
            : const BorderSide(color: DrawRef.fieldBorder),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: selected ? Colors.white : Colors.black,
            ),
          ),
        ),
      ),
    );
  }
}

class DrawHubSegmentTabs extends StatelessWidget {
  const DrawHubSegmentTabs({
    super.key,
    required this.index,
    required this.labels,
    required this.onChanged,
  });

  final int index;
  final List<String> labels;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: DrawRef.padH),
      padding: const EdgeInsets.all(4),
      decoration: const ShapeDecoration(
        color: DrawRef.fieldBg,
        shape: StadiumBorder(),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: index == i ? Colors.black : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    labels[i],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: index == i ? Colors.white : Colors.black54,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class DrawShareBlackCard extends StatelessWidget {
  const DrawShareBlackCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.footer,
    required this.qrData,
  });

  final String title;
  final String subtitle;
  final String footer;
  final String qrData;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(DrawRef.radiusLg),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: QrImageView(
              data: qrData,
              size: 180,
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            footer,
            style: const TextStyle(color: Colors.white60, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

/// Grow section: Draws row (matches other Biz tools, with NEW pill).
class DrawGrowHighlightRow extends StatelessWidget {
  const DrawGrowHighlightRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.loading = false,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DrawRef.page,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: DrawRef.fieldBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: loading ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: DrawRef.fieldBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.emoji_events_outlined,
                  color: Colors.black,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            context.l10n.drawsGrowToolNew,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(subtitle, style: DrawRef.caption),
                  ],
                ),
              ),
              if (loading)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                const Icon(Icons.chevron_right, color: DrawRef.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class DrawExploreHeroCard extends StatelessWidget {
  const DrawExploreHeroCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.endsAt,
    required this.coverImage,
    required this.businessLogoUrl,
    required this.joinLabel,
    required this.onTap,
    this.fullWidth = false,
    this.status,
  });

  final String title;
  final String subtitle;
  final DateTime? endsAt;
  final String? coverImage;
  final String? businessLogoUrl;
  final String joinLabel;
  final VoidCallback onTap;
  final bool fullWidth;
  final String? status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final ink = dark ? Colors.white : Colors.black;
    final cover = coverImage?.trim() ?? '';
    final imageHeight = fullWidth ? 150.0 : 108.0;
    final placeholder = ColoredBox(
      color: dark ? Colors.white10 : DrawRef.fieldBg,
      child: Center(
        child: Icon(
          Icons.card_giftcard_rounded,
          size: 36,
          color: ink.withValues(alpha: 0.35),
        ),
      ),
    );

    return SizedBox(
      width: fullWidth ? double.infinity : 244,
      child: Material(
        color: theme.cardColor,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: dark ? Colors.white12 : DrawRef.fieldBorder,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: imageHeight,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (cover.isEmpty)
                      placeholder
                    else
                      CachedAppImage(url: cover, error: placeholder),
                    Positioned(
                      left: 10,
                      top: 10,
                      child: DrawEndsBadge(
                        endsAt: endsAt,
                        l10n: l10n,
                        compact: true,
                        status: status,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ink,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        DrawAvatar(
                          name: subtitle,
                          photoUrl: businessLogoUrl,
                          radius: 10,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: ink.withValues(alpha: 0.55),
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      height: 36,
                      alignment: Alignment.center,
                      decoration: ShapeDecoration(
                        color: ink,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        joinLabel,
                        style: DrawRef.button(size: 13).copyWith(
                          color: dark ? Colors.black : Colors.white,
                        ),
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

/// PDF page 6: highlighted win notification card in inbox.
class DrawWinNotificationCard extends StatelessWidget {
  const DrawWinNotificationCard({
    super.key,
    required this.title,
    required this.body,
    this.timeLabel = '',
    this.onTap,
  });

  final String title;
  final String body;
  final String timeLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.emoji_events_rounded,
                color: Colors.white,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    if (body.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        body,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 13,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (timeLabel.isNotEmpty) ...[
                const SizedBox(width: 8),
                Text(
                  timeLabel,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
class DrawAlertDialog extends StatelessWidget {
  const DrawAlertDialog({super.key, this.title, this.content, this.actions});

  final Widget? title;
  final Widget? content;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: Colors.black,
            textStyle: DrawRef.button(size: 14),
          ),
        ),
      ),
      child: AlertDialog(
        backgroundColor: DrawRef.page,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        titleTextStyle: DrawRef.sheetTitle.copyWith(
          fontFamily: AppFonts.fontFamily,
          color: Colors.black,
        ),
        contentTextStyle: DrawRef.body.copyWith(
          fontFamily: AppFonts.fontFamily,
          color: Colors.black87,
          fontWeight: FontWeight.w500,
        ),
        title: title,
        content: content,
        actions: actions,
      ),
    );
  }
}

class DrawAvatar extends StatelessWidget {
  const DrawAvatar({
    super.key,
    required this.name,
    this.photoUrl,
    this.radius = 20,
    this.background = DrawRef.fieldBg,
  });

  final String name;
  final String? photoUrl;
  final double radius;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final url = photoUrl?.trim() ?? '';
    final trimmed = name.trim();
    final hasPhoto = url.startsWith('http') && !url.toLowerCase().endsWith('.svg');
    return CircleAvatar(
      radius: radius,
      backgroundColor: background,
      foregroundImage: hasPhoto ? CachedAppImage.provider(url) : null,
      onForegroundImageError: hasPhoto ? (_, __) {} : null,
      child: Text(
        trimmed.isEmpty ? '?' : trimmed.substring(0, 1).toUpperCase(),
        style: TextStyle(
          color: Colors.black,
          fontSize: radius * 0.8,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class DrawEmptyState extends StatelessWidget {
  const DrawEmptyState({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = Icons.emoji_events_outlined,
  });

  final String title;
  final String? subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: DrawRef.fieldBg,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: DrawRef.muted),
            ),
            const SizedBox(height: 16),
            Text(title, textAlign: TextAlign.center, style: DrawRef.h2),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: DrawRef.caption.copyWith(fontSize: 13, height: 1.4),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class DrawInfoBox extends StatelessWidget {
  const DrawInfoBox({super.key, required this.text, this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: DrawRef.cardDecoration(color: DrawRef.fieldBg),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20, color: DrawRef.muted),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Text(text, textAlign: TextAlign.center, style: DrawRef.body),
          ),
        ],
      ),
    );
  }
}

class DrawOptionTile extends StatelessWidget {
  const DrawOptionTile({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: selected ? Colors.black : DrawRef.page,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DrawRef.radius),
          side: BorderSide(
            color: selected ? Colors.black : DrawRef.fieldBorder,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(DrawRef.radius),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: DrawRef.body.copyWith(
                      color: selected ? Colors.white : Colors.black,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.circle_outlined,
                  size: 20,
                  color: selected ? Colors.white : DrawRef.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DrawPillButton extends StatelessWidget {
  const DrawPillButton({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        disabledBackgroundColor: Colors.black26,
        minimumSize: const Size(92, 36),
        maximumSize: const Size(140, 36),
        fixedSize: const Size(92, 36),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: const StadiumBorder(),
        textStyle: DrawRef.button(size: 13),
      ),
      child: Text(label),
    );
  }
}

class DrawKeepVisible extends StatefulWidget {
  const DrawKeepVisible({super.key, required this.child});

  final Widget child;

  @override
  State<DrawKeepVisible> createState() => _DrawKeepVisibleState();
}

class _DrawKeepVisibleState extends State<DrawKeepVisible>
    with WidgetsBindingObserver {
  bool _focused = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    if (_focused) _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 300), _reveal);
  }

  void _reveal() {
    if (!mounted || !_focused) return;
    final target = context.findRenderObject();
    final position = Scrollable.maybeOf(context)?.position;
    if (target == null || position == null) return;
    position.ensureVisible(
      target,
      alignment: 0.2,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (focused) {
        _focused = focused;
        if (focused) _schedule();
      },
      child: widget.child,
    );
  }
}
