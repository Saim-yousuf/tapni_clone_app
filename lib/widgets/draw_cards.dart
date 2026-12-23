import 'package:flutter/material.dart';
import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/l10n/draw_localizations_ext.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';

class DrawNearYouCard extends StatelessWidget {
  const DrawNearYouCard({
    super.key,
    required this.draw,
    required this.onTap,
    this.fullWidth = false,
  });

  final ExploreDrawCard draw;
  final VoidCallback onTap;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DrawExploreHeroCard(
      title: draw.title,
      subtitle: l10n.drawsCardSubtitleJoined(
        draw.businessName,
        draw.joinedCount,
        l10n.drawsFreeEntry,
      ),
      endsAt: draw.endsAt,
      coverImage: draw.coverImage,
      businessLogoUrl: draw.businessPhoto,
      joinLabel: l10n.drawsJoinFree,
      onTap: onTap,
      fullWidth: fullWidth,
      colorSeed: draw.id,
    );
  }
}