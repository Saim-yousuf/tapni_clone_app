import 'package:flutter/material.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';

class DrawCreateTypeFields extends StatelessWidget {
  const DrawCreateTypeFields({
    super.key,
    required this.type,
    required this.quizQuestion,
    required this.quizAnswer,
    required this.matchTitle,
    required this.matchTeam1,
    required this.matchTeam2,
    required this.voteQuestion,
    required this.voteOpt1,
    required this.voteOpt2,
    required this.voteOpt3,
    required this.namePickerWinners,
    required this.purchaseMin,
    required this.allowPurchase,
    required this.onPurchaseMin,
    required this.onAllowPurchase,
    this.matchCollectScore = false,
    this.onMatchCollectScore,
    this.matchStartsAt,
    this.onPickMatchKickoff,
  });

  final String type;
  final TextEditingController quizQuestion;
  final TextEditingController quizAnswer;
  final TextEditingController matchTitle;
  final TextEditingController matchTeam1;
  final TextEditingController matchTeam2;
  final TextEditingController voteQuestion;
  final TextEditingController voteOpt1;
  final TextEditingController voteOpt2;
  final TextEditingController voteOpt3;
  final TextEditingController namePickerWinners;
  final TextEditingController purchaseMin;
  final bool allowPurchase;
  final ValueChanged<String> onPurchaseMin;
  final ValueChanged<bool> onAllowPurchase;
  final bool matchCollectScore;
  final ValueChanged<bool>? onMatchCollectScore;
  final DateTime? matchStartsAt;
  final VoidCallback? onPickMatchKickoff;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (type == 'quiz') {
      return Column(
        children: [
          TextField(
            controller: quizQuestion,
            decoration: InputDecoration(labelText: l10n.drawsCreateQuizQuestion),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: quizAnswer,
            decoration: InputDecoration(labelText: l10n.drawsCreateCorrectAnswer),
          ),
        ],
      );
    }
    if (type == 'match_predict') {
      return Column(
        children: [
          TextField(
            controller: matchTitle,
            decoration: InputDecoration(labelText: l10n.drawsCreateMatchTitle),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: matchTeam1,
            decoration: InputDecoration(labelText: l10n.drawsCreateTeam1),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: matchTeam2,
            decoration: InputDecoration(labelText: l10n.drawsCreateTeam2),
          ),
          if (onPickMatchKickoff != null)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Match starts'),
              subtitle: Text(
                matchStartsAt?.toLocal().toString().split('.').first ??
                    'Tap to set',
              ),
              trailing: const Icon(Icons.schedule_outlined),
              onTap: onPickMatchKickoff,
            ),
          if (onMatchCollectScore != null)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Collect score (optional)'),
              subtitle: const Text(
                'Answers close when the match starts. Correct answers enter the draw.',
              ),
              value: matchCollectScore,
              onChanged: onMatchCollectScore,
            ),
        ],
      );
    }
    if (type == 'vote_poll') {
      return Column(
        children: [
          TextField(
            controller: voteQuestion,
            decoration: InputDecoration(labelText: l10n.drawsCreatePollQuestion),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: voteOpt1,
            decoration: InputDecoration(labelText: l10n.drawsCreateOption1),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: voteOpt2,
            decoration: InputDecoration(labelText: l10n.drawsCreateOption2),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: voteOpt3,
            decoration: InputDecoration(labelText: l10n.drawsCreateOption3),
          ),
        ],
      );
    }
    if (type == 'name_picker') {
      return TextField(
        controller: namePickerWinners,
        keyboardType: TextInputType.number,
        decoration:
            InputDecoration(labelText: l10n.drawsCreateNumberOfWinners),
      );
    }
    if (type == 'buyer_draw') {
      return Column(
        children: [
          TextField(
            controller: purchaseMin,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l10n.drawsCreateMinimumBill),
            onChanged: onPurchaseMin,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.drawsCreateAllowPurchase),
            subtitle: Text(l10n.drawsCreateAllowPurchaseHint),
            value: allowPurchase,
            onChanged: onAllowPurchase,
          ),
        ],
      );
    }
    return const SizedBox.shrink();
  }
}