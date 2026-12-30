import 'package:flutter/material.dart';
import 'package:tapni_app/models/explore_business.dart';
import 'package:tapni_app/models/reward.dart';
import 'package:tapni_app/repository/reward_repo.dart';
import 'package:tapni_app/screens/explore_offer_detail_screen.dart';
import 'package:tapni_app/screens/loyalty_program/customer/customer_program_details_screen.dart';
import 'package:tapni_app/screens/scanned_profile_screen.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';
import 'package:tapni_app/widgets/cached_app_image.dart';

class ExploreRewardsScreen extends StatefulWidget {
  final List<ExploreOffer> offers;
  final int points;

  const ExploreRewardsScreen({
    super.key,
    required this.offers,
    this.points = 0,
  });

  @override
  State<ExploreRewardsScreen> createState() => _ExploreRewardsScreenState();
}

class _ExploreRewardsScreenState extends State<ExploreRewardsScreen> {
  final _controller = PageController(viewportFraction: 0.66);
  final Map<String, RewardEnrollment> _joined = {};
  int _index = 0;
  bool _joining = false;

  @override
  void initState() {
    super.initState();
    _loadMine();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadMine() async {
    final res = await RewardRepo().getMyEnrollments();
    if (!mounted || !res.success) return;
    final data = res.data;
    final list = data is List
        ? data
        : (data is Map ? data['data'] as List? ?? const [] : const []);
    setState(() {
      _joined.clear();
      for (final raw in list.whereType<Map>()) {
        final e = RewardEnrollment.fromJson(Map<String, dynamic>.from(raw));
        final id = e.programId.isNotEmpty ? e.programId : (e.program?.id ?? '');
        if (id.isEmpty) continue;
        final prev = _joined[id];
        if (prev == null || (prev.isClaimed && !e.isClaimed)) _joined[id] = e;
      }
    });
  }

  Future<void> _join(ExploreOffer offer) async {
    if (_joining) return;
    setState(() => _joining = true);
    final res = await RewardRepo().selfEnroll(offer.id);
    if (!mounted) return;
    setState(() => _joining = false);
    if (res.success) {
      await _loadMine();
      if (!mounted) return;
      showAppToast(
        context,
        'You joined ${offer.title}',
        kind: AppToastKind.success,
      );
    } else {
      showAppToast(
        context,
        res.message ?? 'Could not join',
        kind: AppToastKind.error,
      );
    }
  }

  void _openBusiness(ExploreOffer offer) {
    Navigator.of(context).push(
      AppPageRoute(
        builder: (_) => offer.businessUsername.isNotEmpty
            ? ScannedProfileScreen(username: offer.businessUsername)
            : ScannedProfileScreen(user: offer.businessId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final offers = widget.offers;
    final width = MediaQuery.of(context).size.width;
    final cardHeight = width * 0.66 / 0.62 + 28;
    final current = offers.isEmpty
        ? null
        : offers[_index.clamp(0, offers.length - 1)];
    final enrollment = current == null ? null : _joined[current.id];
    final joined = enrollment != null;
    final canClaim = enrollment?.canClaim ?? false;
    final pending = enrollment?.isClaimPending ?? false;
    final claimed = enrollment?.isClaimed ?? false;

    return Scaffold(
      backgroundColor: BarqodyChrome.scaffold,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Row(children: [const CircleBackButton()]),
            ),
            Expanded(
              child: offers.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(
                          'No stamp cards near you yet.',
                          textAlign: TextAlign.center,
                          style: WaUi.body.copyWith(
                            color: BarqodyChrome.secondaryText,
                          ),
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Stamp Cards',
                                  style: WaUi.toolsTitleOf(
                                    size: 28,
                                    weight: FontWeight.w800,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Choose your stamp cards and earn rewards.',
                                  style: WaUi.body.copyWith(
                                    fontSize: 14,
                                    color: BarqodyChrome.secondaryText,
                                  ),
                                ),
                                if (widget.points > 0) ...[
                                  const SizedBox(height: 10),
                                  Text(
                                    '${widget.points} points here. Use them at checkout.',
                                    style: WaUi.body.copyWith(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          SizedBox(
                            height: cardHeight,
                            child: PageView.builder(
                              controller: _controller,
                              itemCount: offers.length,
                              onPageChanged: (i) => setState(() => _index = i),
                              itemBuilder: (_, i) {
                                final o = offers[i];
                                final logo =
                                    (o.logo != null && o.logo!.isNotEmpty)
                                    ? o.logo
                                    : o.businessPhoto;
                                return AnimatedPadding(
                                  duration: const Duration(milliseconds: 200),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: i == _index ? 0 : 14,
                                  ),
                                  child: GestureDetector(
                                    onTap: () => Navigator.of(context).push(
                                      AppPageRoute(
                                        builder: (_) =>
                                            ExploreOfferDetailScreen(offer: o),
                                      ),
                                    ),
                                    child: FittedBox(
                                      fit: BoxFit.contain,
                                      child: SizedBox(
                                        width: 320,
                                        child: OfferStampCard(
                                          offer: o,
                                          totalStamps: o.stamps > 0
                                              ? o.stamps
                                              : 12,
                                          filledStamps:
                                              _joined[o.id]?.stamps ?? 0,
                                          logoUrl: logo,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (var i = 0; i < offers.length && i < 12; i++)
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                  ),
                                  width: i == _index ? 18 : 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: i == _index
                                        ? Colors.black
                                        : const Color(0xFFD0D0D0),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                            ],
                          ),
                          if (current != null) _details(current),
                        ],
                      ),
                    ),
            ),
            if (current != null)
              Container(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
                decoration: const BoxDecoration(
                  color: BarqodyChrome.scaffold,
                  border: Border(top: BorderSide(color: BarqodyChrome.divider)),
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: WaUi.primaryButtonHeight,
                  child: ElevatedButton(
                    onPressed: _joining
                        ? null
                        : joined && !claimed
                        ? () async {
                            await Navigator.of(context).push(
                              AppPageRoute(
                                builder: (_) => CustomerProgramDetailsScreen(
                                  enrollment: enrollment,
                                ),
                              ),
                            );
                            if (mounted) _loadMine();
                          }
                        : () => _join(current),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xFFBDBDBD),
                      disabledForegroundColor: Colors.white,
                      elevation: 0,
                      shape: const StadiumBorder(),
                    ),
                    child: _joining
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            joined && !claimed
                                ? (canClaim
                                      ? 'Claim reward'
                                      : pending
                                      ? 'Claim pending'
                                      : 'Open my card')
                                : claimed
                                ? 'Start a new card'
                                : 'Join',
                            style: WaUi.promoButton.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _details(ExploreOffer o) {
    final logo = (o.logo != null && o.logo!.isNotEmpty)
        ? o.logo
        : o.businessPhoto;
    final total = o.stamps > 0 ? o.stamps : 12;
    final lines = <String>[
      'Collect $total stamps and get ${o.rewardName}.',
      o.earnRule,
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            o.title,
            style: WaUi.toolsTitleOf(
              size: 22,
              weight: FontWeight.w800,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          for (final l in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                l,
                style: WaUi.body.copyWith(
                  fontSize: 15,
                  height: 1.35,
                  color: const Color(0xFF444444),
                ),
              ),
            ),
          if (o.description.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                o.description,
                style: WaUi.body.copyWith(
                  fontSize: 14,
                  height: 1.35,
                  color: BarqodyChrome.secondaryText,
                ),
              ),
            ),
          const SizedBox(height: 16),
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _openBusiness(o),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFEAEAEA)),
              ),
              child: Row(
                children: [
                  ClipOval(
                    child: Container(
                      width: 42,
                      height: 42,
                      color: BarqodyChrome.fieldFill,
                      alignment: Alignment.center,
                      child: logo != null && logo.isNotEmpty
                          ? CachedAppImage(url: logo, width: 42, height: 42)
                          : Text(
                              o.businessName.isNotEmpty
                                  ? o.businessName[0].toUpperCase()
                                  : '?',
                              style: WaUi.body.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          o.businessName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: WaUi.body.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                        if (o.distanceKm != null)
                          Text(
                            o.distanceKm! < 0.1
                                ? '<100 m away'
                                : '${o.distanceKm!.toStringAsFixed(1)} km away',
                            style: WaUi.body.copyWith(
                              fontSize: 13,
                              color: BarqodyChrome.secondaryText,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
