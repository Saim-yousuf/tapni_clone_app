import 'package:flutter/material.dart';
import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/screens/draws/user_draw_detail_screen.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/explore_location.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/widgets/draw_cards.dart';

class ExploreDrawsSeeAllScreen extends StatelessWidget {
  const ExploreDrawsSeeAllScreen({
    super.key,
    required this.draws,
    this.location,
  });

  final List<ExploreDrawCard> draws;
  final ExploreLocation? location;

  void _open(BuildContext context, String drawId) {
    Navigator.of(context).push(
      AppPageRoute(builder: (_) => UserDrawDetailScreen(drawId: drawId)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DrawRef.page,
      appBar: DrawRefAppBar(
        title: context.l10n.drawsNearYouTitle,
        onBack: () => Navigator.pop(context),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: DrawRef.listPadding,
                itemCount: draws.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final d = draws[i];
                  return DrawNearYouCard(
                    draw: d,
                    fullWidth: true,
                    onTap: () => _open(context, d.id),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}