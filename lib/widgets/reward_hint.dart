import 'package:flutter/material.dart';
import 'package:tapni_app/models/reward.dart';
import 'package:tapni_app/repository/reward_repo.dart';
import 'package:tapni_app/screens/loyalty_program/customer/business_rewards_screen.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/cached_app_image.dart';
import 'package:tapni_app/widgets/loyalty_card_design_renderer.dart';

class RewardHint extends StatefulWidget {
  final String businessId;
  final String businessName;
  final String? itemId;
  final bool orderPlaced;
  final EdgeInsets padding;

  const RewardHint({
    super.key,
    required this.businessId,
    required this.businessName,
    this.itemId,
    this.orderPlaced = false,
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
    if (widget.orderPlaced) {
      if (_rewards.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: widget.padding,
        child: _ItemOfferCard(
          progress: _rewards.programs.first,
          headline: 'You will get a stamp when your order is completed',
          footerText: 'We will notify you when it is added',
          buttonLabel: 'View card',
          onTap: () => Navigator.of(context).push(
            AppPageRoute(
              builder: (_) => BusinessRewardsScreen(
                businessId: widget.businessId,
                businessName: widget.businessName,
              ),
            ),
          ),
        ),
      );
    }
    final itemId = widget.itemId;
    if (itemId != null) {
      final match = _rewards.forItem(itemId);
      if (match == null) return const SizedBox.shrink();
      return Padding(
        padding: widget.padding,
        child: _ItemOfferCard(
          progress: match,
          onTap: () => Navigator.of(context).push(
            AppPageRoute(
              builder: (_) => BusinessRewardsScreen(
                businessId: widget.businessId,
                businessName: widget.businessName,
              ),
            ),
          ),
        ),
      );
    }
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

class _ItemOfferCard extends StatelessWidget {
  final ProgramProgress progress;
  final VoidCallback onTap;
  final String headline;
  final String? footerText;
  final String? buttonLabel;

  const _ItemOfferCard({
    required this.progress,
    required this.onTap,
    this.headline = 'Buy this, get 1 stamp',
    this.footerText,
    this.buttonLabel,
  });

  @override
  Widget build(BuildContext context) {
    final program = progress.program;
    final total = program.stamps < 1 ? 1 : program.stamps;
    final have = progress.stamps.clamp(0, total);
    final logo = program.logo.trim().isNotEmpty
        ? program.logo
        : (program.businessPhoto ?? '');
    final subtitle =
        footerText ?? 'Collect $total stamps and get ${progress.rewardName}';

    Widget fallback() => Container(
      color: const Color(0xFFEDEDED),
      alignment: Alignment.center,
      child: logo.trim().isEmpty
          ? const Icon(Icons.card_giftcard_rounded, color: Colors.black)
          : CachedAppImage(
              url: logo,
              width: 64,
              height: 64,
              error: const Icon(
                Icons.card_giftcard_rounded,
                color: Colors.black,
              ),
            ),
    );

    return Material(
      color: const Color(0xFFF7F7F7),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFEAEAEA)),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: program.hasDesign
                      ? LoyaltyCardDesignRenderer(
                          design: program.design!,
                          filledStamps: have,
                          borderRadius: 12,
                          shadows: const [],
                        )
                      : fallback(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      headline,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: WaUi.bodyMedium.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: WaUi.caption.copyWith(
                        fontSize: 12,
                        color: const Color(0xFF6B6B6B),
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Colors.black, width: 1),
                      ),
                      child: Text(
                        '$have / $total Stamps',
                        style: WaUi.caption.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: Colors.black,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
