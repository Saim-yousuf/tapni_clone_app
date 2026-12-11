import 'dart:async';

import 'package:flutter/material.dart';
import 'package:tapni_app/models/explore_business.dart';
import 'package:tapni_app/utils/business_categories.dart';
import 'package:tapni_app/utils/explore_actions.dart';
import 'package:tapni_app/utils/explore_location.dart';
import 'package:tapni_app/utils/money_format.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/cached_app_image.dart';
import 'package:tapni_app/widgets/explore_cards.dart';

const _cardRadius = 18.0;

Widget _photo(BuildContext context, String? url, IconData icon) {
  final palette = ExplorePalette.of(context);
  final fallback = ColoredBox(
    color: palette.fill,
    child: Icon(icon, size: 30, color: palette.muted),
  );
  final value = url?.trim() ?? '';
  if (value.isEmpty) return fallback;
  return CachedAppImage(
    url: value,
    fit: BoxFit.cover,
    placeholder: const ImageShimmerPlaceholder(),
    error: fallback,
  );
}

class _Label extends StatelessWidget {
  final String text;
  final IconData? icon;
  final bool dark;

  const _Label(this.text, {this.icon, this.dark = false});

  @override
  Widget build(BuildContext context) {
    final color = dark ? Colors.white : Colors.black;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: dark ? const Color(0xC7000000) : Colors.white,
        borderRadius: BorderRadius.circular(WaUi.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ExploreCircleButton extends StatelessWidget {
  final String tooltip;
  final VoidCallback onPressed;
  final Widget child;

  const ExploreCircleButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final palette = ExplorePalette.of(context);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: palette.fill,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(width: 38, height: 38, child: Center(child: child)),
        ),
      ),
    );
  }
}

class ExploreShortcut {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const ExploreShortcut(this.label, this.icon, this.onTap);
}

class ExploreShortcutRow extends StatelessWidget {
  final List<ExploreShortcut> shortcuts;

  const ExploreShortcutRow({super.key, required this.shortcuts});

  @override
  Widget build(BuildContext context) {
    final palette = ExplorePalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          for (final shortcut in shortcuts)
            Expanded(
              child: InkWell(
                onTap: shortcut.onTap,
                borderRadius: BorderRadius.circular(_cardRadius),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: palette.fill,
                          borderRadius: BorderRadius.circular(_cardRadius),
                        ),
                        child: Icon(
                          shortcut.icon,
                          size: 22,
                          color: palette.text,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        shortcut.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: palette.text,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ExploreSlide {
  final String title;
  final String subtitle;
  final String button;
  final String image;
  final bool isAd;
  final VoidCallback onTap;

  const ExploreSlide({
    this.title = '',
    this.subtitle = '',
    this.button = '',
    this.image = '',
    this.isAd = false,
    required this.onTap,
  });

  bool get hasText =>
      title.isNotEmpty || subtitle.isNotEmpty || button.isNotEmpty;
}

class ExploreHeroCarousel extends StatefulWidget {
  final List<ExploreSlide> slides;

  const ExploreHeroCarousel({super.key, required this.slides});

  @override
  State<ExploreHeroCarousel> createState() => _ExploreHeroCarouselState();
}

class _ExploreHeroCarouselState extends State<ExploreHeroCarousel> {
  final _controller = PageController();
  Timer? _timer;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      final count = widget.slides.length;
      if (!mounted || count <= 1 || !_controller.hasClients) return;
      _controller.animateToPage(
        (_page + 1) % count,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ExplorePalette.of(context);
    final count = widget.slides.length;
    final current = _page < count ? _page : 0;
    return Column(
      children: [
        SizedBox(
          height: (MediaQuery.sizeOf(context).width * 0.39).clamp(140, 200),
          child: PageView.builder(
            controller: _controller,
            itemCount: count,
            onPageChanged: (index) => setState(() => _page = index),
            itemBuilder: (context, index) => _slide(widget.slides[index]),
          ),
        ),
        if (count > 1) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < count; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == current ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == current ? palette.text : palette.border,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _slide(ExploreSlide slide) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: GestureDetector(
        onTap: slide.onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: ColoredBox(
            color: const Color(0xFF111111),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (slide.image.isNotEmpty)
                  CachedAppImage(
                    url: slide.image,
                    fit: BoxFit.cover,
                    placeholder: const ImageShimmerPlaceholder(),
                    error: const SizedBox.shrink(),
                  ),
                if (slide.hasText) ...[
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xE0000000),
                          Color(0x8C000000),
                          Color(0x00000000),
                        ],
                        stops: [0, 0.55, 1],
                      ),
                    ),
                  ),
                  FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: 0.72,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (slide.title.isNotEmpty)
                            Flexible(
                              child: Text(
                                slide.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  height: 1.15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          if (slide.subtitle.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              slide.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xE6FFFFFF),
                                fontSize: 12,
                              ),
                            ),
                          ],
                          if (slide.button.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            _Label(slide.button),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
                if (slide.isAd)
                  const Positioned(top: 10, right: 10, child: _Label('Ad')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ExploreSlimBanner extends StatelessWidget {
  final ExploreSlide slide;

  const ExploreSlimBanner({super.key, required this.slide});

  @override
  Widget build(BuildContext context) {
    final palette = ExplorePalette.of(context);
    final textOnly = slide.image.isEmpty;
    final imageOnly = !slide.hasText;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Material(
        color: palette.fill,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: slide.onTap,
          child: SizedBox(
            height: 78,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Row(
                  children: [
                    if (!imageOnly)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (slide.title.isNotEmpty)
                                Text(
                                  slide.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: palette.text,
                                    fontSize: 13,
                                    height: 1.25,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              if (slide.subtitle.isNotEmpty)
                                Text(
                                  slide.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: palette.muted,
                                    fontSize: 11.5,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    if (!textOnly)
                      imageOnly
                          ? Expanded(
                              child: _photo(
                                context,
                                slide.image,
                                Icons.image_outlined,
                              ),
                            )
                          : SizedBox(
                              width: 112,
                              height: 78,
                              child: _photo(
                                context,
                                slide.image,
                                Icons.image_outlined,
                              ),
                            ),
                  ],
                ),
                if (slide.isAd)
                  const Positioned(top: 8, right: 8, child: _Label('Ad')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ExploreShopCard extends StatelessWidget {
  final ExploreBusiness business;
  final ExploreCoupon? coupon;
  final bool hasStampCard;

  const ExploreShopCard({
    super.key,
    required this.business,
    this.coupon,
    this.hasStampCard = false,
  });

  String? get _couponText {
    final value = coupon;
    if (value == null) return null;
    final off = value.discountType == 'percentage'
        ? '${value.discountValue.round()}% off'
        : '${formatMoney(value.discountValue, currency: value.currency)} off';
    return value.code.isEmpty ? off : '$off · ${value.code}';
  }

  @override
  Widget build(BuildContext context) {
    final palette = ExplorePalette.of(context);
    final photo = business.coverPhoto?.isNotEmpty == true
        ? business.coverPhoto
        : business.profilePhoto;
    final details = [
      if (business.businessCategory.isNotEmpty)
        businessCategoryLabel(context, business.businessCategory),
      if (business.delivers) 'Delivery',
    ].join(' · ');
    final open = business.openNow;
    final tag = _couponText ?? (hasStampCard ? 'Stamp card' : null);

    return SizedBox(
      width: 216,
      child: Material(
        color: palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_cardRadius),
          side: BorderSide(color: palette.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => openExploreBusiness(context, business.username),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 98,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _photo(context, photo, Icons.storefront_outlined),
                    if (business.distanceKm != null)
                      Positioned(
                        top: 9,
                        right: 9,
                        child: _Label(
                          formatDistanceKm(business.distanceKm!),
                          dark: true,
                        ),
                      ),
                    if (tag != null)
                      Positioned(
                        left: 9,
                        right: 9,
                        bottom: 9,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _Label(
                            tag,
                            icon: _couponText == null
                                ? Icons.card_giftcard_rounded
                                : Icons.confirmation_number_outlined,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(11, 8, 11, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      business.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.text,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text.rich(
                      TextSpan(
                        children: [
                          if (open != null)
                            TextSpan(
                              text: open ? 'Open' : 'Closed',
                              style: TextStyle(
                                color: open ? palette.text : palette.muted,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          if (open != null && details.isNotEmpty)
                            const TextSpan(text: ' · '),
                          TextSpan(text: details),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: palette.muted, fontSize: 11.5),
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

class ExploreDealCard extends StatefulWidget {
  final ExploreItem item;

  const ExploreDealCard({super.key, required this.item});

  @override
  State<ExploreDealCard> createState() => _ExploreDealCardState();
}

class _ExploreDealCardState extends State<ExploreDealCard> {
  bool _adding = false;

  ExploreItem get item => widget.item;

  Future<void> _quickAdd() async {
    if (_adding) return;
    setState(() => _adding = true);
    await ExploreActions.quickAdd(context, item);
    if (mounted) setState(() => _adding = false);
  }

  Widget? _action(ExplorePalette palette) {
    if (item.section == 'services') {
      return GestureDetector(
        onTap: () => ExploreActions.openCatalogItem(context, item),
        child: const _Label('Book'),
      );
    }
    if (item.section != 'food' && item.section != 'products') return null;
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: _quickAdd,
        child: SizedBox(
          width: 30,
          height: 30,
          child: Center(
            child: _adding
                ? const SizedBox(
                    width: 15,
                    height: 15,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.black,
                    ),
                  )
                : const Icon(Icons.add_rounded, size: 19, color: Colors.black),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = ExplorePalette.of(context);
    final badge = item.openNow == false
        ? 'Closed'
        : item.discountPercent > 0
        ? '${item.discountPercent}% OFF'
        : '';
    final action = _action(palette);
    final original = item.originalPrice ?? 0;

    return SizedBox(
      width: 140,
      child: Material(
        color: palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: palette.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => ExploreActions.openCatalogItem(context, item),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 104,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _photo(context, item.image, Icons.shopping_bag_outlined),
                    if (badge.isNotEmpty)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: _Label(badge, dark: true),
                      ),
                    if (action != null)
                      Positioned(right: 8, bottom: 8, child: action),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.text,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      item.businessName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: palette.muted, fontSize: 11.5),
                    ),
                    const SizedBox(height: 4),
                    Text.rich(
                      TextSpan(
                        text: formatMoney(
                          item.price,
                          currency: item.currency,
                          freeLabel: 'Free',
                        ),
                        children: [
                          if (original > item.price) const TextSpan(text: '  '),
                          if (original > item.price)
                            TextSpan(
                              text: formatMoney(
                                original,
                                currency: item.currency,
                              ),
                              style: TextStyle(
                                color: palette.muted,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w400,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.text,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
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

class ExploreStayCard extends StatelessWidget {
  final ExploreItem item;

  const ExploreStayCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
      child: GestureDetector(
        onTap: () => ExploreActions.openCatalogItem(context, item),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_cardRadius),
          child: SizedBox(
            height: 136,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _photo(context, item.image, Icons.hotel_outlined),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Color(0xD1000000), Color(0x00000000)],
                      stops: [0, 0.75],
                    ),
                  ),
                ),
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 12,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.businessName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${item.name} · ${formatMoney(item.price, currency: item.currency)} / night',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xE6FFFFFF),
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      const _Label('Book'),
                    ],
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
