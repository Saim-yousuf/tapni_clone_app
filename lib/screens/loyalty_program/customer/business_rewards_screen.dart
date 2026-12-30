import 'package:flutter/material.dart';
import 'package:tapni_app/models/explore_business.dart';
import 'package:tapni_app/models/reward.dart';
import 'package:tapni_app/screens/explore_rewards_screen.dart';
import 'package:tapni_app/repository/reward_repo.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';
import 'package:tapni_app/widgets/profile_empty_state.dart';

class BusinessRewardsScreen extends StatefulWidget {
  final String businessId;
  final String businessName;

  const BusinessRewardsScreen({
    super.key,
    required this.businessId,
    required this.businessName,
  });

  @override
  State<BusinessRewardsScreen> createState() => _BusinessRewardsScreenState();
}

class _BusinessRewardsScreenState extends State<BusinessRewardsScreen> {
  final _repo = RewardRepo();
  BusinessRewards? _rewards;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rewards = await _repo.getBusinessRewards(widget.businessId);
    if (mounted) setState(() => _rewards = rewards);
  }

  ExploreOffer _offerOf(RewardProgram p) => ExploreOffer(
    id: p.id,
    title: p.title,
    label: p.label,
    description: p.description,
    logo: p.logo,
    stampIcon: p.stampIcon,
    unstampIcon: p.unstampIcon,
    stamps: p.stamps,
    theme: p.theme,
    design: p.design,
    businessId: p.businessId ?? widget.businessId,
    businessName: (p.businessName ?? '').isNotEmpty
        ? p.businessName!
        : widget.businessName,
    businessUsername: p.businessUsername ?? '',
    businessPhoto: p.businessPhoto,
    eligibleItemName: p.eligibleCatalogItemName,
    earnDescription: p.earnDescription,
    rewardTitle: p.rewardTitle,
  );

  @override
  Widget build(BuildContext context) {
    final rewards = _rewards;
    if (rewards != null && !rewards.isEmpty) {
      return ExploreRewardsScreen(
        offers: [for (final item in rewards.programs) _offerOf(item.program)],
        points: rewards.points,
      );
    }

    return Scaffold(
      backgroundColor: BarqodyChrome.scaffold,
      body: SafeArea(
        child: Column(
          children: [
            const BarqodyTitleBar(title: 'Rewards'),
            Expanded(
              child: rewards == null
                  ? const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Center(
                      child: ProfileEmptyState(
                        icon: Icons.card_giftcard_rounded,
                        title: 'No rewards yet',
                        subtitle: 'This business has no stamp card right now.',
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
