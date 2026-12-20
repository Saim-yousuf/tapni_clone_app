import 'package:flutter/material.dart';
import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/screens/draws/user_draw_detail_screen.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/explore_location.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';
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
      backgroundColor: BarqodyChrome.scaffold,
      body: SafeArea(
        child: Column(
          children: [
            BarqodyTitleBar(title: context.l10n.drawsNearYouTitle),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 700;
                  if (wide) {
                    return ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: draws.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, i) {
                        final d = draws[i];
                        return DrawNearYouCard(
                          draw: d,
                          onTap: () => _open(context, d.id),
                        );
                      },
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    scrollDirection: Axis.horizontal,
                    itemCount: draws.length,
                    itemBuilder: (context, i) {
                      final d = draws[i];
                      return DrawNearYouCard(
                        draw: d,
                        onTap: () => _open(context, d.id),
                      );
                    },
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