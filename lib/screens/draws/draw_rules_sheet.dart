import 'package:flutter/material.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/repository/draw_repo.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';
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
      return Padding(
        padding: DrawRef.sheetPadding,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data?['title']?.toString() ?? l10n.drawsRulesTitle,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              if (data?['fairnessNote'] != null)
                Text(
                  data!['fairnessNote'].toString(),
                  style: TextStyle(color: BarqodyChrome.secondaryText),
                ),
              if (data?['regionNote'] != null) ...[
                const SizedBox(height: 8),
                Text(
                  data!['regionNote'].toString(),
                  style: TextStyle(color: BarqodyChrome.secondaryText),
                ),
              ],
              const SizedBox(height: 16),
              Text(
                l10n.drawsRulesPrizes,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              for (final p in (data?['prizes'] as List? ?? []))
                if (p is Map)
                  Text('${p['rank']}: ${p['label']}'),
              const SizedBox(height: 12),
              Text(
                l10n.drawsRulesEntrySteps,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              for (final c in (data?['conditions'] as List? ?? []))
                if (c is Map)
                  Text(
                    '${c['required'] == false ? l10n.drawsRulesBonusPrefix : ""}${c['label'] ?? c['kind']}',
                  ),
            ],
          ),
        ),
      );
    },
  );
}