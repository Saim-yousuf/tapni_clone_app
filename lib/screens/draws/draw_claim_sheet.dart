import 'package:flutter/material.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/screens/draws/draw_winner_claim_body.dart';

/// Bottom-sheet winner presentation (reuses [DrawWinnerClaimBody]).
Future<void> showDrawClaimSheet(
  BuildContext context, {
  required DrawWinner win,
  required String drawTitle,
  required String businessName,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          16,
          24,
          24 + MediaQuery.paddingOf(ctx).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            DrawWinnerClaimBody(
              win: win,
              drawTitle: drawTitle,
              businessName: businessName,
              showFullScreenActions: true,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(ctx.l10n.close),
            ),
          ],
        ),
      );
    },
  );
}