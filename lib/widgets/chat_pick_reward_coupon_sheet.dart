import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tapni_app/models/explore_business.dart';
import 'package:tapni_app/providers/chat_provider.dart';
import 'package:tapni_app/providers/profile_provider.dart';
import 'package:tapni_app/repository/explore_repo.dart';
import 'package:tapni_app/services/chat_share.dart';
import 'package:tapni_app/utils/explore_location.dart';
import 'package:tapni_app/widgets/chat_ui.dart';
import 'package:tapni_app/widgets/sheet_scaffold.dart';

Future<void> showChatPickRewardSheet(
  BuildContext context, {
  required String threadId,
}) {
  return showAppModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) =>
        _ChatPickMarketplaceSheet(threadId: threadId, mode: _PickMode.reward),
  );
}

Future<void> showChatPickCouponSheet(
  BuildContext context, {
  required String threadId,
}) {
  return showAppModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) =>
        _ChatPickMarketplaceSheet(threadId: threadId, mode: _PickMode.coupon),
  );
}

enum _PickMode { reward, coupon }

class _ChatPickMarketplaceSheet extends StatefulWidget {
  final String threadId;
  final _PickMode mode;

  const _ChatPickMarketplaceSheet({required this.threadId, required this.mode});

  @override
  State<_ChatPickMarketplaceSheet> createState() =>
      _ChatPickMarketplaceSheetState();
}

class _ChatPickMarketplaceSheetState extends State<_ChatPickMarketplaceSheet> {
  final _repo = ExploreRepo();
  final _search = TextEditingController();
  Timer? _debounce;
  bool _loading = true;
  String? _error;
  List<ExploreOffer> _offers = const [];
  List<ExploreCoupon> _coupons = const [];

  @override
  void initState() {
    super.initState();
    _load();
    _search.addListener(() {
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 350), _load);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final loc = await ExploreLocation.load();
    final res = await _repo.getNearby(
      lat: loc?.latitude,
      lng: loc?.longitude,
      radiusKm: (loc?.radiusKm ?? 25).toDouble(),
      q: _search.text.trim().isEmpty ? null : _search.text.trim(),
      limit: 40,
    );
    if (!mounted) return;
    if (!res.success) {
      setState(() {
        _loading = false;
        _error = res.message ?? 'Could not load';
      });
      return;
    }
    final parsed = _repo.parseNearby(res.data);
    setState(() {
      _loading = false;
      _offers = parsed.offers;
      _coupons = parsed.coupons;
      if (widget.mode == _PickMode.reward) {
        _error = _offers.isEmpty ? 'No reward programs found' : null;
      } else {
        _error = _coupons.isEmpty ? 'No coupons found' : null;
      }
    });
  }

  Future<void> _sendReward(ExploreOffer offer) async {
    final senderId = context.read<ProfileProvider>().profile.id ?? '';
    Navigator.of(context).pop();
    unawaited(
      context.read<ChatProvider>().sendCard(
        threadId: widget.threadId,
        kind: 'reward',
        refId: offer.id,
        snapshot: ChatShare.rewardOfferSnapshot(offer),
        senderId: senderId,
      ),
    );
  }

  Future<void> _sendCoupon(ExploreCoupon coupon) async {
    final senderId = context.read<ProfileProvider>().profile.id ?? '';
    Navigator.of(context).pop();
    unawaited(
      context.read<ChatProvider>().sendCard(
        threadId: widget.threadId,
        kind: 'coupon',
        refId: coupon.id,
        snapshot: ChatShare.couponSnapshot(coupon),
        senderId: senderId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reward = widget.mode == _PickMode.reward;
    final icon = reward
        ? Icons.card_giftcard_outlined
        : Icons.local_offer_outlined;
    return ChatSheet(
      title: reward ? 'Pick reward card' : 'Pick coupon',
      heightFactor: 0.86,
      child: Column(
        children: [
          ChatSearchField(controller: _search, hint: 'Search nearby…'),
          Expanded(
            child: _loading
                ? const ChatLoader()
                : _error != null
                ? ChatEmptyState(icon: icon, title: _error!)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    itemCount: reward ? _offers.length : _coupons.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      if (reward) {
                        final o = _offers[i];
                        return ChatRowTile(
                          title: o.title,
                          subtitle: o.businessName,
                          leading: Icon(icon, color: Colors.black),
                          onTap: () => _sendReward(o),
                        );
                      }
                      final c = _coupons[i];
                      return ChatRowTile(
                        title: c.title,
                        subtitle: c.code.isNotEmpty
                            ? '${c.businessName} · ${c.code}'
                            : c.businessName,
                        leading: Icon(icon, color: Colors.black),
                        onTap: () => _sendCoupon(c),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
