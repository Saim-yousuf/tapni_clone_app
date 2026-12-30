import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tapni_app/models/reward.dart';
import 'package:tapni_app/providers/explore_cart_provider.dart';
import 'package:tapni_app/repository/reward_repo.dart';
import 'package:tapni_app/screens/explore_delivery_address_sheet.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';

class ClaimRewardScreen extends StatefulWidget {
  final RewardEnrollment enrollment;

  const ClaimRewardScreen({super.key, required this.enrollment});

  @override
  State<ClaimRewardScreen> createState() => _ClaimRewardScreenState();
}

class _ClaimRewardScreenState extends State<ClaimRewardScreen> {
  final _noteCtrl = TextEditingController();
  bool _loading = true;
  bool _submitting = false;
  String? _loadError;

  bool _needsFulfillment = true;
  bool _acceptPickup = true;
  bool _acceptDelivery = true;
  bool _canPlace = true;
  String _blockMessage = '';
  List<String> _areas = const [];

  String _mode = 'takeaway';
  String _area = '';

  String get _rewardName {
    final p = widget.enrollment.program;
    final t = p?.rewardTitle.trim() ?? '';
    return t.isNotEmpty ? t : 'your reward';
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    final res = await RewardRepo().claimOptions(widget.enrollment.id);
    if (!mounted) return;
    if (!res.success) {
      setState(() {
        _loading = false;
        _loadError = res.message ?? 'Could not load claim options';
      });
      return;
    }
    final data = res.data;
    final root = data is Map ? (data['data'] ?? data) : null;
    final m = root is Map
        ? Map<String, dynamic>.from(root)
        : <String, dynamic>{};
    setState(() {
      _needsFulfillment = m['needsFulfillment'] != false;
      _acceptPickup = m['acceptPickup'] != false;
      _acceptDelivery = m['acceptDelivery'] != false;
      _canPlace = m['canPlaceOrder'] != false;
      _blockMessage = m['message']?.toString() ?? '';
      _areas = [
        for (final a in (m['deliveryAreas'] as List? ?? const []))
          if (a.toString().trim().isNotEmpty) a.toString().trim(),
      ];
      if (!_acceptPickup && _acceptDelivery) _mode = 'delivery';
      _loading = false;
    });
  }

  Future<void> _pickAddress() async {
    await showExploreDeliveryAddressSheet(context);
    if (mounted) setState(() {});
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final cart = context.read<ExploreCartProvider>();
    final isDelivery = _needsFulfillment && _mode == 'delivery';
    final address = cart.deliveryDisplayAddress.trim();
    if (isDelivery && address.isEmpty) {
      showAppToast(
        context,
        'Add your delivery address',
        kind: AppToastKind.info,
      );
      return;
    }
    if (isDelivery && _areas.isNotEmpty && _area.isEmpty) {
      showAppToast(context, 'Choose a delivery area', kind: AppToastKind.info);
      return;
    }
    setState(() => _submitting = true);
    final note = [
      _noteCtrl.text.trim(),
      if (isDelivery && cart.deliveryNotes.trim().isNotEmpty)
        cart.deliveryNotes.trim(),
    ].where((e) => e.isNotEmpty).join(' · ');
    final res = await RewardRepo().claimReward(
      widget.enrollment.id,
      details: {
        if (_needsFulfillment) 'orderType': _mode,
        if (isDelivery) 'address': address,
        if (isDelivery && _area.isNotEmpty) 'deliveryArea': _area,
        if (note.isNotEmpty) 'notes': note,
      },
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (res.success) {
      Navigator.of(context).pop(res);
    } else {
      showAppToast(
        context,
        res.message ?? 'Could not claim reward',
        kind: AppToastKind.error,
      );
    }
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: WaUi.caption.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
        color: BarqodyChrome.secondaryText,
      ),
    ),
  );

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? Colors.black : const Color(0xFFE0E0E0),
          ),
        ),
        child: Text(
          label,
          style: WaUi.body.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<ExploreCartProvider>();
    final isDelivery = _needsFulfillment && _mode == 'delivery';
    final address = cart.deliveryDisplayAddress.trim();
    return Scaffold(
      backgroundColor: BarqodyChrome.scaffold,
      body: SafeArea(
        child: Column(
          children: [
            const BarqodyTitleBar(title: 'Claim reward'),
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : _loadError != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _loadError!,
                              textAlign: TextAlign.center,
                              style: WaUi.body,
                            ),
                            const SizedBox(height: 12),
                            TextButton(
                              onPressed: _load,
                              child: const Text('Try again'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7F7F7),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFEAEAEA),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: const BoxDecoration(
                                    color: Colors.black,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.card_giftcard_rounded,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _rewardName,
                                        style: WaUi.body.copyWith(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.black,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Free · no payment needed',
                                        style: WaUi.body.copyWith(
                                          fontSize: 13,
                                          color: BarqodyChrome.secondaryText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!_canPlace && _blockMessage.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF8E8),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                _blockMessage,
                                style: WaUi.body.copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                          if (_needsFulfillment) ...[
                            const SizedBox(height: 22),
                            _label('HOW DO YOU WANT IT?'),
                            Wrap(
                              spacing: 8,
                              children: [
                                if (_acceptPickup)
                                  _chip(
                                    'Pickup',
                                    _mode == 'takeaway',
                                    () => setState(() => _mode = 'takeaway'),
                                  ),
                                if (_acceptDelivery)
                                  _chip(
                                    'Delivery',
                                    _mode == 'delivery',
                                    () => setState(() => _mode = 'delivery'),
                                  ),
                              ],
                            ),
                            if (isDelivery) ...[
                              const SizedBox(height: 18),
                              _label('DELIVERY ADDRESS'),
                              InkWell(
                                onTap: _pickAddress,
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: const Color(0xFFE8E8E8),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.location_on_outlined,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          address.isEmpty
                                              ? 'Add address'
                                              : address,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: WaUi.body.copyWith(
                                            fontSize: 15,
                                            color: address.isEmpty
                                                ? BarqodyChrome.secondaryText
                                                : Colors.black,
                                          ),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.chevron_right_rounded,
                                        color: Colors.black45,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (_areas.isNotEmpty) ...[
                                const SizedBox(height: 18),
                                _label('DELIVERY AREA'),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    for (final a in _areas)
                                      _chip(
                                        a,
                                        _area == a,
                                        () => setState(() => _area = a),
                                      ),
                                  ],
                                ),
                              ],
                            ] else ...[
                              const SizedBox(height: 10),
                              Text(
                                'You will pick it up from the business.',
                                style: WaUi.body.copyWith(
                                  fontSize: 13,
                                  color: BarqodyChrome.secondaryText,
                                ),
                              ),
                            ],
                          ],
                          const SizedBox(height: 22),
                          _label('NOTE FOR THE BUSINESS (OPTIONAL)'),
                          TextField(
                            controller: _noteCtrl,
                            maxLines: 2,
                            textCapitalization: TextCapitalization.sentences,
                            style: WaUi.body.copyWith(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            decoration: WaUi.fieldDecoration(
                              hintText: 'e.g. No sugar',
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            if (!_loading && _loadError == null)
              Container(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
                decoration: const BoxDecoration(
                  color: BarqodyChrome.scaffold,
                  border: Border(top: BorderSide(color: BarqodyChrome.divider)),
                ),
                child: PillButton(
                  label: 'Claim free reward',
                  loading: _submitting,
                  enabled: _canPlace && !_submitting,
                  onPressed: _submit,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
