import 'package:flutter/material.dart';
import 'package:tapni_app/utils/constant.dart';
import 'package:tapni_app/utils/explore_location.dart';
import 'package:tapni_app/utils/money_format.dart';
import 'package:tapni_app/widgets/cached_app_image.dart';

class ShopProductCard extends StatelessWidget {
  static const double radius = 16;
  static const double imageAspectRatio = 1.25;

  final String title;
  final String? imageUrl;
  final String sellerName;
  final double price;
  final String currency;
  final double avgRating;
  final String badgeLabel;
  final VoidCallback onTap;
  final bool isDark;
  final double? originalPrice;
  final double? distanceKm;

  const ShopProductCard({
    super.key,
    required this.title,
    this.imageUrl,
    this.sellerName = '',
    this.price = 0,
    this.currency = 'PKR',
    this.avgRating = 0,
    this.badgeLabel = '',
    required this.onTap,
    this.isDark = false,
    this.originalPrice,
    this.distanceKm,
  });

  static String formatPrice(
    double price, {
    String? currency,
    String freeLabel = 'Free',
  }) {
    return formatMoney(price, currency: currency, freeLabel: freeLabel);
  }

  @override
  Widget build(BuildContext context) {
    final surface = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final titleColor = isDark ? Colors.white : const Color(0xFF111B21);
    final muted = isDark ? const Color(0xFFB0B3B8) : const Color(0xFF667781);

    return Material(
      color: surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(
          color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: imageAspectRatio,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildImage(),
                  if (badgeLabel.isNotEmpty)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.78),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          badgeLabel,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: titleColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          sellerName.trim(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: muted, fontSize: 11.5),
                        ),
                      ),
                      if (distanceKm != null)
                        Text(
                          ' · ${formatDistanceKm(distanceKm!)}',
                          maxLines: 1,
                          style: TextStyle(color: muted, fontSize: 11.5),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            text: formatPrice(price, currency: currency),
                            children: [
                              if ((originalPrice ?? 0) > price)
                                const TextSpan(text: '  '),
                              if ((originalPrice ?? 0) > price)
                                TextSpan(
                                  text: formatPrice(
                                    originalPrice!,
                                    currency: currency,
                                  ),
                                  style: TextStyle(
                                    color: muted,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w400,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: titleColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (Constants.reviewsEnabled && avgRating > 0) ...[
                        const SizedBox(width: 4),
                        Icon(Icons.star_rounded, size: 13, color: titleColor),
                        const SizedBox(width: 2),
                        Text(
                          avgRating.toStringAsFixed(1),
                          style: TextStyle(color: titleColor, fontSize: 11.5),
                        ),
                      ],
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

  Widget _buildImage() {
    final url = imageUrl?.trim() ?? '';
    final fallback = ColoredBox(
      color: isDark ? const Color(0xFF2A2B2C) : const Color(0xFFF4F5F7),
      child: Icon(
        Icons.shopping_bag_outlined,
        size: 36,
        color: isDark ? const Color(0xFF8A8D91) : const Color(0xFF9AA3AB),
      ),
    );
    if (url.isEmpty) return fallback;
    return CachedAppImage(
      url: url,
      fit: BoxFit.cover,
      placeholder: const ImageShimmerPlaceholder(),
      error: ColoredBox(
        color: isDark ? const Color(0xFF2A2B2C) : const Color(0xFFF4F5F7),
        child: Icon(
          Icons.broken_image_outlined,
          size: 32,
          color: isDark ? const Color(0xFF8A8D91) : const Color(0xFF9AA3AB),
        ),
      ),
    );
  }
}
