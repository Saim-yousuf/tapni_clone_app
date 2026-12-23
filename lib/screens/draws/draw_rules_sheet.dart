import 'package:flutter/material.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/repository/draw_repo.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';

Future<void> showDrawRulesSheet(BuildContext context, String drawId) async {
  final rules = await DrawRepo().fetchDrawRules(drawId);
  if (!context.mounted) return;
  final l10n = context.l10n;
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) {
      final data = rules;
      return SizedBox(
        width: double.infinity,
        child: SingleChildScrollView(
          padding: DrawRef.sheetPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data?['title']?.toString() ?? l10n.drawsRulesTitle,
                style: DrawRef.sheetTitle,
              ),
              const SizedBox(height: 12),
              if (data?['fairnessNote'] != null)
                Text(
                  data!['fairnessNote'].toString(),
                  style: DrawRef.caption.copyWith(fontSize: 13, height: 1.4),
                ),
              if (data?['regionNote'] != null) ...[
                const SizedBox(height: 8),
                Text(
                  data!['regionNote'].toString(),
                  style: DrawRef.caption.copyWith(fontSize: 13, height: 1.4),
                ),
              ],
              const SizedBox(height: 16),
              Text(
                l10n.drawsRulesPrizes,
                style: DrawRef.body,
              ),
              for (final p in (data?['prizes'] as List? ?? []))
                if (p is Map)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '${p['rank']}. ${p['label']}',
                      style: DrawRef.label,
                    ),
                  ),
              const SizedBox(height: 12),
              Text(
                l10n.drawsRulesEntrySteps,
                style: DrawRef.body,
              ),
              for (final c in (data?['conditions'] as List? ?? []))
                if (c is Map)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '${c['required'] == false ? l10n.drawsRulesBonusPrefix : ""}${c['label'] ?? c['kind']}',
                      style: DrawRef.label,
                    ),
                  ),
            ],
          ),
        ),
      );
    },
  );
}