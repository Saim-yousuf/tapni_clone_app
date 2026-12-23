import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/utils/draw_deep_link.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';

Future<void> showDrawPosterSheet(
  BuildContext context, {
  required String drawId,
  required String title,
  required String businessName,
  required DateTime? endsAt,
  String? qrData,
}) async {
  final qrPayload = (qrData != null && qrData.trim().isNotEmpty)
      ? qrData.trim()
      : DrawDeepLink.appUri(drawId);
  final key = GlobalKey();
  final endsLabel = endsAt != null
      ? drawRefShortDate(endsAt.toLocal(), withTime: true)
      : context.l10n.drawsPosterEndsSoon;
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) {
      final sheetL10n = ctx.l10n;
      return Padding(
        padding: DrawRef.sheetPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(DrawRef.radius),
              child: RepaintBoundary(
              key: key,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                color: Colors.black,
                child: Column(
                  children: [
                    Text(
                      sheetL10n.drawsPosterScanToJoin,
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 8),
                    QrImageView(
                      data: qrPayload,
                      size: 180,
                      backgroundColor: Colors.white,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      sheetL10n.drawsPosterEndsLine(businessName, endsLabel),
                      style: const TextStyle(color: Colors.white54),
                    ),
                  ],
                ),
              ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.black,
                      side: const BorderSide(color: Colors.black, width: 1.2),
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(DrawRef.radius),
                      ),
                      textStyle: DrawRef.button(size: 13),
                    ),
                    onPressed: () async {
                      try {
                        final boundary = key.currentContext?.findRenderObject()
                            as RenderRepaintBoundary?;
                        if (boundary == null) return;
                        final image = await boundary.toImage(pixelRatio: 3);
                        final bytes = await image.toByteData(
                          format: ui.ImageByteFormat.png,
                        );
                        if (bytes == null) return;
                        await Gal.putImageBytes(
                          bytes.buffer.asUint8List(),
                          name: 'draw_poster_$drawId',
                        );
                        if (ctx.mounted) {
                          showAppToast(
                            ctx,
                            sheetL10n.drawsPosterSaved,
                            kind: AppToastKind.success,
                          );
                        }
                      } catch (e) {
                        if (ctx.mounted) {
                          showAppToast(
                            ctx,
                            sheetL10n.drawsPosterSaveFailed,
                            kind: AppToastKind.error,
                          );
                        }
                      }
                    },
                    child: Text(sheetL10n.drawsDownloadPoster),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(DrawRef.radius),
                      ),
                      textStyle: DrawRef.button(size: 13),
                    ),
                    onPressed: () => Share.share(
                      sheetL10n.drawsPosterShareMessage(
                        title,
                        DrawDeepLink.webUrl(drawId),
                      ),
                    ),
                    child: Text(sheetL10n.drawsShareDraw),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}