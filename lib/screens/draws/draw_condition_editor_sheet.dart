import 'package:flutter/material.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';
import 'package:tapni_app/l10n/app_localizations.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/models/draw_models.dart';

const _conditionKinds = [
  'follow_barqody',
  'open_instagram',
  'open_tiktok',
  'open_facebook',
  'open_youtube',
  'open_snapchat',
  'qr_scan',
  'secret_code',
  'order_booking',
  'minimum_bill',
  'stamp_card',
  'invite_friend',
];

String drawConditionKindLabel(String kind, AppLocalizations l10n) {
  switch (kind) {
    case 'follow_barqody':
      return l10n.drawsConditionKindFollowBarqody;
    case 'open_instagram':
      return l10n.drawsConditionKindOpenInstagram;
    case 'open_tiktok':
      return l10n.drawsConditionKindOpenTiktok;
    case 'open_facebook':
      return l10n.drawsConditionKindOpenFacebook;
    case 'open_youtube':
      return l10n.drawsConditionKindOpenYoutube;
    case 'open_snapchat':
      return 'Visit Snapchat';
    case 'qr_scan':
      return l10n.drawsConditionKindQrScan;
    case 'secret_code':
      return l10n.drawsConditionKindSecretCode;
    case 'order_booking':
      return l10n.drawsConditionKindOrderBooking;
    case 'minimum_bill':
      return l10n.drawsConditionKindMinimumBill;
    case 'stamp_card':
      return l10n.drawsConditionKindStampCard;
    case 'invite_friend':
      return l10n.drawsConditionKindInviteFriend;
    default:
      return kind;
  }
}

Future<DrawCondition?> showDrawConditionEditorSheet(
  BuildContext context, {
  DrawCondition? existing,
}) async {
  var kind = existing?.kind ?? 'open_instagram';
  var required = existing?.required ?? true;
  var bonus = existing?.bonusEntries ?? 0;
  var maxBonus = existing?.maxBonus ?? 0;
  final label = TextEditingController(text: existing?.label ?? '');
  final detail = TextEditingController(text: existing?.detail ?? '');
  final code = TextEditingController(text: existing?.meta?['code']?.toString() ?? '');

  return showModalBottomSheet<DrawCondition>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      final l10n = ctx.l10n;
      return Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          bottom:
              MediaQuery.viewInsetsOf(ctx).bottom +
              MediaQuery.paddingOf(ctx).bottom +
              16,
        ),
        child: StatefulBuilder(
          builder: (context, setLocal) {
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: kind,
                    decoration: drawWizardInputDecoration(l10n.drawsConditionStepType),
                    items: [
                      for (final k in _conditionKinds)
                        DropdownMenuItem(
                          value: k,
                          child: Text(drawConditionKindLabel(k, l10n)),
                        ),
                    ],
                    onChanged: (v) => setLocal(() => kind = v ?? kind),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: label,
                    decoration: drawWizardInputDecoration(l10n.drawsConditionLabel),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: detail,
                    decoration: drawWizardInputDecoration(
                      'Link or short note (optional)',
                    ),
                  ),
                  if (kind == 'secret_code') ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: code,
                      decoration: drawWizardInputDecoration(
                        l10n.drawsConditionSecretCode,
                      ),
                    ),
                  ],
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.drawsConditionRequiredToEnter,
                      style: DrawRef.body,
                    ),
                    activeTrackColor: Colors.black,
                    value: required,
                    onChanged: (v) => setLocal(() => required = v),
                  ),
                  if (!required) ...[
                    TextFormField(
                      initialValue: '$bonus',
                      keyboardType: TextInputType.number,
                      decoration: drawWizardInputDecoration(
                        'Extra entries each time (e.g. 1)',
                      ),
                      onChanged: (v) => bonus = int.tryParse(v) ?? bonus,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue: '$maxBonus',
                      keyboardType: TextInputType.number,
                      decoration: drawWizardInputDecoration(
                        'Max extra entries from this step',
                      ),
                      onChanged: (v) => maxBonus = int.tryParse(v) ?? maxBonus,
                    ),
                  ],
                  const SizedBox(height: 12),
                  DrawRefPrimaryButton(
                    label: l10n.drawsConditionSaveStep,
                    onPressed: () {
                      if (!required && bonus < 1) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Bonus steps need at least 1 extra entry per completion.',
                            ),
                          ),
                        );
                        return;
                      }
                      final id = existing?.id ??
                          'c_${DateTime.now().millisecondsSinceEpoch}';
                      Navigator.pop(
                        ctx,
                        DrawCondition(
                          id: id,
                          kind: kind,
                          label: label.text.trim().isEmpty
                              ? drawConditionKindLabel(kind, l10n)
                              : label.text.trim(),
                          detail: detail.text.trim(),
                          required: required,
                          bonusEntries: required ? 0 : bonus,
                          maxBonus: required ? 0 : maxBonus,
                          meta: kind == 'secret_code'
                              ? {'code': code.text.trim()}
                              : null,
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ),
      );
    },
  );
}