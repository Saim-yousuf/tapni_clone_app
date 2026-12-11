import 'package:flutter/material.dart';
import 'package:tapni_app/models/explore_business.dart';
import 'package:tapni_app/screens/scanned_profile_screen.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/business_categories.dart';
import 'package:tapni_app/utils/constant.dart';
import 'package:tapni_app/utils/explore_actions.dart';
import 'package:tapni_app/utils/explore_location.dart';
import 'package:tapni_app/utils/money_format.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/cached_app_image.dart';
import 'package:tapni_app/widgets/shop_product_card.dart';

const _green = Color(0xFF10A375);
const _red = Color(0xFFDC2626);

class ExplorePalette {
  final bool isDark;

  const ExplorePalette._(this.isDark);

  factory ExplorePalette.of(BuildContext context) =>
      ExplorePalette._(Theme.of(context).brightness == Brightness.dark);

  Color get text => isDark ? Colors.white : WaUi.primaryText;
  Color get inverse => isDark ? Colors.black : Colors.white;
  Color get muted => isDark ? const Color(0xFFB0B3B8) : const Color(0xFF8E8E93);
  Color get background => isDark ? Colors.black : WaUi.toolsScaffold;
  Color get surface => isDark ? const Color(0xFF1A1A1A) : WaUi.surface;
  Color get fill => isDark ? const Color(0xFF2A2B2C) : const Color(0xFFF2F2F7);
  Color get border =>
      isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA);

  BoxDecoration card() => BoxDecoration(
    color: surface,
    borderRadius: BorderRadius.circular(WaUi.radiusLg),
    border: Border.all(color: border),
  );
}

class ExploreCard extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;

  const ExploreCard({super.key, required this.child, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = ExplorePalette.of(context);
    return Material(
      color: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(WaUi.radiusLg),
        side: BorderSide(color: palette.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: child),
    );
  }
}

void openExploreBusiness(BuildContext context, String username) {
  if (username.isEmpty) return;
  Navigator.of(context).push(
    AppPageRoute(builder: (_) => ScannedProfileScreen(username: username)),
  );
}

class ExploreItemCard extends StatelessWidget {
  final ExploreItem item;

  const ExploreItemCard({super.key, required this.item});

  String get _badge {
    if (item.openNow == false) return 'Closed';
    if (item.discountPercent > 0) return '${item.discountPercent}% OFF';
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return ShopProductCard(
      title: item.name,
      imageUrl: item.image,
      sellerName: item.businessName,
      price: item.price,
      originalPrice: item.originalPrice,
      currency: item.currency,
      avgRating: item.reviewCount > 0 ? item.avgRating : 0,
      distanceKm: item.distanceKm,
      badgeLabel: _badge,
      isDark: Theme.of(context).brightness == Brightness.dark,
      onTap: () => ExploreActions.openCatalogItem(context, item),
    );
  }
}

class ExploreItemWrap extends StatelessWidget {
  final List<ExploreItem> items;

  const ExploreItemWrap({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;
        final columns = (constraints.maxWidth / 220).floor().clamp(2, 4);
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final item in items)
              SizedBox(
                width: width,
                child: ExploreItemCard(item: item),
              ),
          ],
        );
      },
    );
  }
}

class ExploreBusinessTile extends StatelessWidget {
  final ExploreBusiness business;

  const ExploreBusinessTile({super.key, required this.business});

  @override
  Widget build(BuildContext context) {
    final palette = ExplorePalette.of(context);
    final photo = business.coverPhoto?.isNotEmpty == true
        ? business.coverPhoto!
        : (business.profilePhoto ?? '');
    final fallback = ColoredBox(
      color: palette.fill,
      child: Icon(Icons.storefront_outlined, color: palette.muted),
    );
    final details = [
      if (business.businessCategory.isNotEmpty)
        businessCategoryLabel(context, business.businessCategory),
      if (business.distanceKm != null)
        formatDistanceKm(business.distanceKm!)
      else if (business.city.isNotEmpty)
        business.city,
    ].join(' · ');
    final statusStyle = TextStyle(color: palette.muted, fontSize: 12);

    return ExploreCard(
      onTap: () => openExploreBusiness(context, business.username),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                width: 80,
                height: 80,
                child: photo.isEmpty
                    ? fallback
                    : CachedAppImage(
                        url: photo,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        placeholder: ColoredBox(color: palette.fill),
                        error: fallback,
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    business.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: palette.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    details,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: statusStyle,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (business.openNow != null)
                        Text(
                          business.openNow! ? 'Open' : 'Closed',
                          style: TextStyle(
                            color: business.openNow! ? _green : _red,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      if (Constants.reviewsEnabled && business.reviewCount > 0)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star_rounded,
                              size: 14,
                              color: palette.text,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '${business.avgRating.toStringAsFixed(1)} (${business.reviewCount})',
                              style: TextStyle(
                                color: palette.text,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      if (business.delivers)
                        Text('Delivery', style: statusStyle),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ExploreCouponCard extends StatelessWidget {
  final ExploreCoupon coupon;

  const ExploreCouponCard({super.key, required this.coupon});

  String get _value {
    if (coupon.discountType == 'percentage') {
      return '${coupon.discountValue.round()}%\nOFF';
    }
    return '${formatMoney(coupon.discountValue, currency: coupon.currency)}\nOFF';
  }

  @override
  Widget build(BuildContext context) {
    final palette = ExplorePalette.of(context);
    return _OfferShell(
      onTap: () => openExploreBusiness(context, coupon.businessUsername),
      leading: Padding(
        padding: const EdgeInsets.all(6),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            _value,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: palette.text,
              fontSize: 15,
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),
        ),
      ),
      title: coupon.title,
      subtitle: [
        coupon.businessName,
        if (coupon.distanceKm != null)
          formatDistanceKm(coupon.distanceKm!),
      ].join(' · '),
      footnote: coupon.code.isEmpty ? '' : 'Code: ${coupon.code}',
    );
  }
}

class _OfferShell extends StatelessWidget {
  final Widget leading;
  final String title;
  final String subtitle;
  final String footnote;
  final VoidCallback onTap;

  const _OfferShell({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.footnote,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = ExplorePalette.of(context);
    return ExploreCard(
      onTap: onTap,
      child: Container(
        width: 264,
        constraints: const BoxConstraints(minHeight: 108),
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              alignment: Alignment.center,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: palette.fill,
                borderRadius: BorderRadius.circular(12),
              ),
              child: leading,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: palette.text,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: palette.muted, fontSize: 12),
                  ),
                  if (footnote.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      footnote,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.text,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
