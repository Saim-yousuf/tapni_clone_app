import 'package:flutter/material.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/l10n/draw_localizations_ext.dart';
import 'package:tapni_app/repository/draw_repo.dart';
import 'package:tapni_app/widgets/app_toast.dart';

Future<bool?> showDrawReportSheet(BuildContext context, String drawId) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      final l10n = ctx.l10n;
      final otherCtrl = TextEditingController();
      String? selected;

      return StatefulBuilder(
        builder: (context, setSt) {
          final reasons = [
            ('spam', l10n.drawsReportSpam),
            ('misleading', l10n.drawsReportMisleading),
            ('inappropriate', l10n.drawsReportInappropriate),
            ('other', l10n.drawsReportOther),
          ];

          Future<void> submit() async {
            if (selected == null) return;
            var reason = selected!;
            if (reason == 'other') {
              final extra = otherCtrl.text.trim();
              if (extra.isNotEmpty) reason = 'other:$extra';
            }
            final res = await DrawRepo().reportDraw(drawId, reason: reason);
            if (!context.mounted) return;
            if (res.success) {
              Navigator.pop(ctx, true);
              showAppToast(
                ctx,
                l10n.drawsThankYouReport,
                kind: AppToastKind.success,
              );
            } else {
              showAppToast(
                ctx,
                res.message ?? l10n.failed,
                kind: AppToastKind.error,
              );
            }
          }

          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              20 + MediaQuery.paddingOf(ctx).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.drawsReportTitle,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                ...reasons.map(
                  (r) => RadioListTile<String>(
                    value: r.$1,
                    groupValue: selected,
                    onChanged: (v) => setSt(() => selected = v),
                    title: Text(r.$2),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                if (selected == 'other')
                  TextField(
                    controller: otherCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.drawsReportOther,
                    ),
                    maxLines: 2,
                  ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: selected == null ? null : submit,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(l10n.drawsSubmit),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}