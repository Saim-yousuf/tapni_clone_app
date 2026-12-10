import 'package:flutter/material.dart';
import 'package:tapni_app/models/explore_business.dart';
import 'package:tapni_app/screens/scanned_profile_screen.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/business_categories.dart';
import 'package:tapni_app/utils/constant.dart';
import 'package:tapni_app/utils/explore_actions.dart';
import 'package:tapni_app/utils/money_format.dart';
import 'package:tapni_app/widgets/cached_app_image.dart';
import 'package:tapni_app/widgets/shop_product_card.dart';

const _green = Color(0xFF10A375);
const _muted = Color(0xFF6B7280);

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
    if (item.openNow == false) return 'Closed now';
    if (item.discountPercent > 0) return '${item.discountPercent}% OFF';
    return switch (item.section) {
      'food' => 'Food',
      'services' => 'Service',
      'stays' => 'Stay',
      _ => 'Product',
    };
  }

  @override
  Widget build(BuildContext context) {
    return ShopProductCard(
      title: item.name,
      imageUrl: item.image,
      category: item.category,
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
              SizedBox(width: width, child: ExploreItemCard(item: item)),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final text = isDark ? Colors.white : const Color(0xFF111827);
    final imageBg = isDark ? const Color(0xFF2A2B2C) : const Color(0xFFF4F4F5);
    final photo = business.coverPhoto?.isNotEmpty == true
        ? business.coverPhoto!
        : (business.profilePhoto ?? '');
    final fallback = ColoredBox(
      color: imageBg,
      child: const Icon(Icons.storefront_outlined, color: _muted),
    );
    final details = [
      if (business.businessCategory.isNotEmpty)
        businessCategoryLabel(context, business.businessCategory),
      if (business.distanceKm != null)
        '${business.distanceKm!.toStringAsFixed(1)} km'
      else if (business.city.isNotEmpty)
        business.city,
    ].join(' · ');

    return Material(
      color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isDark ? const Color(0xFF3A3B3C) : const Color(0xFFE8E8ED),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openExploreBusiness(context, business.username),
        child: Row(
          children: [
            SizedBox(
              width: 92,
              height: 96,
              child: photo.isEmpty
                  ? fallback
                  : CachedAppImage(
                      url: photo,
                      width: 92,
                      height: 96,
                      fit: BoxFit.cover,
                      placeholder: ColoredBox(color: imageBg),
                      error: fallback,
                    ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      business.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: text,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      details,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (Constants.reviewsEnabled)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 14,
                                color: Color(0xFFF5A623),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                business.reviewCount > 0
                                    ? '${business.avgRating.toStringAsFixed(1)} (${business.reviewCount})'
                                    : 'New',
                                style: TextStyle(
                                  color: text,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        if (business.openNow != null)
                          Text(
                            business.openNow! ? 'Open' : 'Closed',
                            style: TextStyle(
                              color: business.openNow!
                                  ? _green
                                  : const Color(0xFFDC2626),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        if (business.delivers)
                          const Text(
                            'Delivery',
                            style: TextStyle(color: _muted, fontSize: 12),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 10),
              child: Icon(Icons.chevron_right_rounded, color: _muted),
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
    return Material(
      color: Colors.black,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openExploreBusiness(context, coupon.businessUsername),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              SizedBox(
                width: 72,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _value,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFFBBF24),
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      coupon.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      [
                        coupon.businessName,
                        if (coupon.distanceKm != null)
                          '${coupon.distanceKm!.toStringAsFixed(1)} km',
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                    if (coupon.code.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(
                        'Code: ${coupon.code}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white54),
            ],
          ),
        ),
      ),
    );
  }
}
