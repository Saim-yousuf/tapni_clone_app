import 'package:flutter/material.dart';
import 'package:tapni_app/models/reward.dart';
import 'package:tapni_app/repository/reward_repo.dart';
import 'package:tapni_app/screens/loyalty_program/customer/business_rewards_screen.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';

class RewardHint extends StatefulWidget {
  final String businessId;
  final String businessName;
  final String? itemId;
  final EdgeInsets padding;

  const RewardHint({
    super.key,
    required this.businessId,
    required this.businessName,
    this.itemId,
    this.padding = const EdgeInsets.only(top: 14),
  });

  @override
  State<RewardHint> createState() => _RewardHintState();
}

class _RewardHintState extends State<RewardHint> {
  BusinessRewards _rewards = const BusinessRewards();

  @override
  void initState() {
    super.initState();
    RewardRepo().getBusinessRewards(widget.businessId).then((rewards) {
      if (mounted) setState(() => _rewards = rewards);
    });
  }

  String? get _text {
    final itemId = widget.itemId;
    if (itemId != null) {
      final match = _rewards.forItem(itemId);
      if (match == null) return null;
      return 'Buy this and get 1 stamp · ${match.stamps} of ${match.program.stamps} collected';
    }
    if (_rewards.isEmpty) return null;
    final first = _rewards.programs.first;
    return '${first.program.earnRuleLabel}. Your stamp is added when the order is completed, and we will notify you.';
  }

  @override
  Widget build(BuildContext context) {
    final text = _text;
    if (text == null) return const SizedBox.shrink();

    return Padding(
      padding: widget.padding,
      child: Material(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => Navigator.of(context).push(
            AppPageRoute(
              builder: (_) => BusinessRewardsScreen(
                businessId: widget.businessId,
                businessName: widget.businessName,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Icon(Icons.card_giftcard_rounded, color: Colors.black),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    style: WaUi.body.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Colors.black54),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
