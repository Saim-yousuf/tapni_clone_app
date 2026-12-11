import 'package:flutter/material.dart';
import 'package:tapni_app/models/reward.dart';
import 'package:tapni_app/repository/reward_repo.dart';
import 'package:tapni_app/screens/loyalty_program/customer/customer_loyalty_home_screen.dart';
import 'package:tapni_app/screens/loyalty_program/customer/customer_program_details_screen.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';
import 'package:tapni_app/widgets/profile_empty_state.dart';
import 'package:tapni_app/widgets/stamp_card.dart';
import 'package:tapni_app/widgets/app_toast.dart';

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
  String? _joiningId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rewards = await _repo.getBusinessRewards(widget.businessId);
    if (mounted) setState(() => _rewards = rewards);
  }

  Future<void> _join(RewardProgram program) async {
    setState(() => _joiningId = program.id);
    final res = await _repo.selfEnroll(program.id);
    if (!mounted) return;
    if (!res.success) {
      showAppToast(
        context,
        res.message ?? 'Could not join',
        kind: AppToastKind.error,
      );
    }
    await _load();
    if (mounted) setState(() => _joiningId = null);
  }

  Future<void> _open(Widget screen) async {
    await Navigator.of(context).push(AppPageRoute(builder: (_) => screen));
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final rewards = _rewards;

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
                  : rewards.isEmpty
                      ? const Center(
                          child: ProfileEmptyState(
                            icon: Icons.card_giftcard_rounded,
                            title: 'No rewards yet',
                            subtitle:
                                'This business has no stamp card right now.',
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                          children: [
                            if (rewards.points > 0) ...[
                              _box(
                                Row(
                                  children: [
                                    const Icon(Icons.stars_rounded, size: 28),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        '${rewards.points} points here. Use them at checkout.',
                                        style: WaUi.body.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            for (final item in rewards.programs) ...[
                              _programCard(item),
                              const SizedBox(height: 12),
                            ],
                            _howItWorks(),
                            TextButton(
                              onPressed: () =>
                                  _open(const CustomerLoyaltyHomeScreen()),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.black,
                              ),
                              child: const Text('See all my reward cards'),
                            ),
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _box(Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEAEAEA)),
      ),
      child: child,
    );
  }

  Widget _programCard(ProgramProgress item) {
    final program = item.program;
    final enrollment = item.enrollment;
    final total = program.stamps;
    final done = item.stamps.clamp(0, total);
    final complete = enrollment?.isCompleted ?? false;

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StampCard(
            width: double.infinity,
            title: program.title,
            businessName: widget.businessName,
            photo: program.businessPhoto,
            rule: program.earnRuleLabel,
            reward: item.rewardName,
            total: total,
            done: done,
          ),
          const SizedBox(height: 10),
          Text(
            enrollment == null
                ? 'You join automatically with your first qualifying order.'
                : complete
                    ? 'Card complete. Open it to claim ${item.rewardName}.'
                    : '$done of $total stamps · ${total - done} more to go',
            style: WaUi.body.copyWith(
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 10),
          if (enrollment == null)
            PillButton(
              label: 'Join now',
              loading: _joiningId == program.id,
              onPressed: () => _join(program),
            )
          else
            PillButton(
              label: complete ? 'Claim reward' : 'Open my card',
              filled: complete,
              onPressed: () => _open(
                CustomerProgramDetailsScreen(enrollment: enrollment),
              ),
            ),
        ],
      );
  }

  Widget _howItWorks() {
    const steps = [
      'Order while logged in with BarQody.',
      'Your stamp is added when the business marks the order completed.',
      'You get a notification for every stamp and when the card is full.',
      'Find all your cards in Tools → My reward cards.',
    ];
    return _box(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'How it works',
            style: WaUi.bodyMedium.copyWith(
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                '${i + 1}. ${steps[i]}',
                style: WaUi.body.copyWith(color: BarqodyChrome.secondaryText),
              ),
            ),
        ],
      ),
    );
  }
}
