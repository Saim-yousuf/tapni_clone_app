import 'package:flutter/material.dart';
import 'package:tapni_app/widgets/link_platform_icon.dart';

enum ProfileFeatureKind {
  website,
  menu,
  products,
  services,
  portfolio,
  catalog,
  reviews,
  rewards,
  draws,
}

class ProfileFeatureIcon extends StatelessWidget {
  const ProfileFeatureIcon({
    super.key,
    required this.kind,
    this.size = 60,
  });

  final ProfileFeatureKind kind;
  final double size;

  static ProfileFeatureKind kindForCatalog({
    String? catalogType,
    String label = '',
  }) {
    final l = label.toLowerCase();
    if (l.contains('room')) return ProfileFeatureKind.services;
    return switch ((catalogType ?? '').trim().toLowerCase()) {
      'menu' => ProfileFeatureKind.menu,
      'products' => ProfileFeatureKind.products,
      'services' => ProfileFeatureKind.services,
      'portfolio' => ProfileFeatureKind.portfolio,
      'catalog' => ProfileFeatureKind.catalog,
      _ => ProfileFeatureKind.website,
    };
  }

  static ProfileFeatureKind? kindForShortcutIcon(IconData icon) {
    if (icon == Icons.star_rounded) return ProfileFeatureKind.reviews;
    if (icon == Icons.card_giftcard_rounded ||
        icon == Icons.card_giftcard_outlined) {
      return ProfileFeatureKind.rewards;
    }
    if (icon == Icons.emoji_events_outlined ||
        icon == Icons.emoji_events_rounded ||
        icon == Icons.celebration_outlined) {
      return ProfileFeatureKind.draws;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final radius = LinkPlatformIcon.cornerRadius(size);
    final spec = _spec(kind);
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: spec.gradient,
          ),
        ),
        child: spec.asset != null
            ? Padding(
                padding: EdgeInsets.all(size * (spec.assetPad ?? 0.16)),
                child: Image.asset(
                  spec.asset!,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                  errorBuilder: (_, __, ___) =>
                      _glyph(spec, size),
                ),
              )
            : _glyph(spec, size),
      ),
    );
  }

  Widget _glyph(_FeatureIconSpec spec, double size) {
    return Center(
      child: Icon(
        spec.icon,
        size: size * 0.44,
        color: spec.iconColor,
      ),
    );
  }
}

class _FeatureIconSpec {
  const _FeatureIconSpec({
    required this.gradient,
    required this.icon,
    required this.iconColor,
    this.asset,
    this.assetPad,
  });

  final List<Color> gradient;
  final IconData icon;
  final Color iconColor;
  final String? asset;
  final double? assetPad;
}

_FeatureIconSpec _spec(ProfileFeatureKind kind) {
  switch (kind) {
    case ProfileFeatureKind.website:
      return const _FeatureIconSpec(
        gradient: [Color(0xFFDBEAFE), Color(0xFF93C5FD)],
        icon: Icons.language_rounded,
        iconColor: Color(0xFF1D4ED8),
        asset: 'assets/images/png/link.png',
        assetPad: 0.2,
      );
    case ProfileFeatureKind.menu:
      return const _FeatureIconSpec(
        gradient: [Color(0xFFFFEDD5), Color(0xFFFDBA74)],
        icon: Icons.restaurant_menu_rounded,
        iconColor: Color(0xFFC2410C),
        asset: 'assets/images/png/spoon-fork.png',
        assetPad: 0.18,
      );
    case ProfileFeatureKind.products:
      return const _FeatureIconSpec(
        gradient: [Color(0xFFD1FAE5), Color(0xFF6EE7B7)],
        icon: Icons.shopping_bag_rounded,
        iconColor: Color(0xFF047857),
        asset: 'assets/images/png/bag-icon.png',
        assetPad: 0.2,
      );
    case ProfileFeatureKind.services:
      return const _FeatureIconSpec(
        gradient: [Color(0xFFEDE9FE), Color(0xFFC4B5FD)],
        icon: Icons.event_available_rounded,
        iconColor: Color(0xFF6D28D9),
      );
    case ProfileFeatureKind.portfolio:
      return const _FeatureIconSpec(
        gradient: [Color(0xFFFCE7F3), Color(0xFFF9A8D4)],
        icon: Icons.photo_library_rounded,
        iconColor: Color(0xFFBE185D),
      );
    case ProfileFeatureKind.catalog:
      return const _FeatureIconSpec(
        gradient: [Color(0xFFE2E8F0), Color(0xFFCBD5E1)],
        icon: Icons.grid_view_rounded,
        iconColor: Color(0xFF334155),
      );
    case ProfileFeatureKind.reviews:
      return const _FeatureIconSpec(
        gradient: [Color(0xFFFEF3C7), Color(0xFFFCD34D)],
        icon: Icons.star_rounded,
        iconColor: Color(0xFFB45309),
        asset: 'assets/images/png/star-icon.png',
        assetPad: 0.17,
      );
    case ProfileFeatureKind.rewards:
      return const _FeatureIconSpec(
        gradient: [Color(0xFFF3E8FF), Color(0xFFD8B4FE)],
        icon: Icons.card_giftcard_rounded,
        iconColor: Color(0xFF7E22CE),
        asset: 'assets/images/png/pd-stat-rewards.png',
        assetPad: 0.14,
      );
    case ProfileFeatureKind.draws:
      return const _FeatureIconSpec(
        gradient: [Color(0xFFFFE4E6), Color(0xFFFDA4AF)],
        icon: Icons.celebration_rounded,
        iconColor: Color(0xFFE11D48),
        asset: 'assets/images/png/cards-arena.png',
        assetPad: 0.14,
      );
  }
}