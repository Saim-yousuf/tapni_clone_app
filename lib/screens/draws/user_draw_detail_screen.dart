import 'package:flutter/material.dart';
import 'dart:convert';

import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tapni_app/l10n/app_localizations.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/l10n/draw_localizations_ext.dart';
import 'package:tapni_app/screens/draws/draw_report_sheet.dart';
import 'package:tapni_app/screens/draws/user_draw_checklist_screen.dart';
import 'package:tapni_app/screens/draws/user_draw_joined_screen.dart';
import 'package:tapni_app/screens/draws/draw_qr_scan_page.dart';
import 'package:tapni_app/screens/draws/user_draw_winner_screen.dart';
import 'package:tapni_app/screens/draws/draw_rules_sheet.dart';
import 'package:tapni_app/utils/draw_deep_link.dart';
import 'package:tapni_app/utils/draw_qr_parser.dart';
import 'package:tapni_app/widgets/draw_countdown.dart';
import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/repository/draw_repo.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';
import 'package:url_launcher/url_launcher.dart';

class UserDrawDetailScreen extends StatefulWidget {
  const UserDrawDetailScreen({
    super.key,
    required this.drawId,
    this.pendingQrRaw,
  });

  final String drawId;
  final String? pendingQrRaw;

  @override
  State<UserDrawDetailScreen> createState() => _UserDrawDetailScreenState();
}

class _UserDrawDetailScreenState extends State<UserDrawDetailScreen> {
  final _repo = DrawRepo();
  bool _loading = true;
  BusinessDraw? _draw;
  DrawParticipation? _participation;
  DrawWinner? _myWin;
  List<DrawPhotoEntry> _photos = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final res = await _repo.fetchPublicDraw(widget.drawId);
    if (!mounted) return;
    var photos = <DrawPhotoEntry>[];
    if (res.draw?.type == 'photo_contest') {
      photos = await _repo.fetchPhotoEntries(widget.drawId);
    }
    if (!mounted) return;
    setState(() {
      _loading = false;
      _draw = res.draw;
      _participation = res.participation;
      _myWin = res.myWin;
      _photos = photos;
    });
    await _applyPendingQrScan(res.draw);
  }

  Future<void> _applyPendingQrScan(BusinessDraw? draw) async {
    final raw = widget.pendingQrRaw?.trim();
    if (raw == null || raw.isEmpty || draw == null) return;
    DrawCondition? qrStep;
    for (final c in draw.conditions) {
      if (c.kind == 'qr_scan') {
        qrStep = c;
        break;
      }
    }
    if (qrStep == null || _isDone(qrStep.id)) return;
    final parsed = DrawQrParser.tryParse(raw);
    final qrValue = parsed?.qrToken ?? raw;
    await _repo.completeCondition(
      widget.drawId,
      conditionId: qrStep.id,
      payload: {'qr': qrValue},
    );
    if (mounted) await _load();
  }

  int get _requiredTotal {
    final draw = _draw;
    if (draw == null) return 0;
    return draw.conditions.where((c) => c.required).length;
  }

  int get _requiredDone {
    final draw = _draw;
    if (draw == null) return 0;
    return draw.conditions
        .where((c) => c.required && _isDone(c.id))
        .length;
  }

  Set<String> get _completed =>
      _participation?.completedConditions.toSet() ?? {};

  bool _isDone(String id) => _completed.contains(id);

  int get _requiredLeft {
    final draw = _draw;
    if (draw == null) return 0;
    final required = draw.conditions.where((c) => c.required);
    return required.where((c) => !_isDone(c.id)).length;
  }

  Future<void> _completeCondition(
    DrawCondition c, {
    Map<String, dynamic>? payload,
  }) async {
    final res = await _repo.completeCondition(
      widget.drawId,
      conditionId: c.id,
      payload: payload,
    );
    if (!mounted) return;
    if (res.success) {
      await _load();
    } else {
      showAppToast(
        context,
        res.message ?? context.l10n.drawsCouldNotUpdate,
        kind: AppToastKind.error,
      );
    }
  }

  Future<void> _handleCondition(DrawCondition c) async {
    switch (c.kind) {
      case 'follow_barqody':
        await _completeCondition(c);
      case 'open_instagram':
      case 'open_tiktok':
      case 'open_facebook':
      case 'open_youtube':
      case 'open_snapchat':
        final url = c.detail.startsWith('http')
            ? c.detail
            : 'https://${c.detail}';
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
        await _completeCondition(c);
      case 'qr_scan':
        if (!mounted) return;
        final qr = await Navigator.of(context).push<String>(
          MaterialPageRoute(
            builder: (_) => const DrawQrScanPage(),
          ),
        );
        if (qr != null) {
          await _completeCondition(c, payload: {'qr': qr});
        }
      case 'secret_code':
        if (!mounted) return;
        final code = await showDialog<String>(
          context: context,
          builder: (ctx) {
            final ctrl = TextEditingController();
            final dlgL10n = ctx.l10n;
            return AlertDialog(
              title: Text(dlgL10n.drawsEnterCode),
              content: TextField(controller: ctrl),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(dlgL10n.cancel),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
                  child: Text(dlgL10n.drawsOk),
                ),
              ],
            );
          },
        );
        if (code != null && code.isNotEmpty) {
          await _completeCondition(c, payload: {'code': code});
        }
      case 'invite_friend':
        final draw = _draw;
        if (draw == null) return;
        await Share.share(
          context.l10n.drawsJoinShareMessage(
            draw.title,
            DrawDeepLink.webUrl(draw.id),
          ),
        );
        await _completeCondition(c, payload: {'invited': true});
      case 'order_booking':
      case 'minimum_bill':
        if (!mounted) return;
        final orderId = await showDialog<String>(
          context: context,
          builder: (ctx) {
            final ctrl = TextEditingController();
            final dlgL10n = ctx.l10n;
            return AlertDialog(
              title: Text(dlgL10n.drawsOrderIdTitle),
              content: TextField(
                controller: ctrl,
                decoration: InputDecoration(
                  hintText: dlgL10n.drawsOrderIdHint,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(dlgL10n.cancel),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
                  child: Text(dlgL10n.drawsVerify),
                ),
              ],
            );
          },
        );
        if (orderId != null && orderId.isNotEmpty) {
          await _completeCondition(c, payload: {'orderId': orderId});
        }
      default:
        await _completeCondition(c);
    }
  }

  Future<void> _uploadPhoto() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    final b64 = 'data:image/jpeg;base64,${base64Encode(bytes)}';
    final res = await _repo.completeCondition(
      widget.drawId,
      conditionId: '__photo__',
      payload: {'photoUrl': b64},
    );
    if (!mounted) return;
    if (res.success) await _load();
  }

  bool get _drawClosed {
    final draw = _draw;
    if (draw == null) return true;
    if (draw.status == 'ended') return true;
    final end = draw.endsAt;
    if (end != null && end.isBefore(DateTime.now())) return true;
    return false;
  }

  Future<void> _report() async {
    await showDrawReportSheet(context, widget.drawId);
  }

  Future<void> _openJoinedScreen({
    int? entryNumber,
    int? ticketCount,
    DateTime? endsAt,
  }) async {
    final draw = _draw;
    if (draw == null) return;
    await Navigator.of(context).push(
      AppPageRoute(
        builder: (_) => UserDrawJoinedScreen(
          drawId: widget.drawId,
          title: draw.title,
          initialEntryNumber:
              entryNumber ?? _participation?.entryNumber,
          initialTicketCount:
              ticketCount ?? _participation?.ticketCount,
          endsAt: endsAt ?? draw.endsAt,
        ),
      ),
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draw = _draw;
    final joined = _participation?.hasJoined ?? false;
    final isCreator = _participation?.viewerIsCreator ?? false;
    final voted = _completed.contains('__voted__');
    return Scaffold(
      backgroundColor: DrawRef.page,
      body: _loading
          ? const SafeArea(child: Center(child: CircularProgressIndicator()))
          : draw == null
              ? SafeArea(child: Center(child: Text(l10n.drawsNotFound)))
              : Column(
                  children: [
                    if (draw.coverImage != null &&
                        draw.coverImage!.isNotEmpty)
                      SizedBox(
                        height: 220,
                        width: double.infinity,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.network(draw.coverImage!, fit: BoxFit.cover),
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.black.withValues(alpha: 0.35),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                            SafeArea(
                              child: Row(
                                children: [
                                  IconButton(
                                    onPressed: () => Navigator.pop(context),
                                    icon: const Icon(
                                      Icons.arrow_back_ios_new_rounded,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    onPressed: _report,
                                    icon: const Icon(
                                      Icons.flag_outlined,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Positioned(
                              left: 16,
                              bottom: 16,
                              child: DrawEndsBadge(
                                endsAt: draw.endsAt,
                                l10n: l10n,
                                status: _drawClosed ? 'ended' : draw.status,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      SafeArea(
                        child: DrawRefAppBar(
                          title: l10n.drawsTitle,
                          trailing: IconButton(
                            icon: const Icon(Icons.flag_outlined),
                            onPressed: _report,
                          ),
                        ),
                      ),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _load,
                        child: ListView(
                          padding: DrawRef.listPadding,
                          children: [
                            if (_myWin != null)
                              GestureDetector(
                                onTap: () {
                                  Navigator.of(context).push(
                                    AppPageRoute(
                                      builder: (_) => UserDrawWinnerScreen(
                                        drawId: widget.drawId,
                                      ),
                                    ),
                                  );
                                },
                                child: _winBanner(l10n, _myWin!),
                              ),
                            if (!_drawClosed &&
                                (draw.coverImage == null ||
                                    draw.coverImage!.isEmpty))
                              DrawCountdownHero(endsAt: draw.endsAt, l10n: l10n),
                            const SizedBox(height: 8),
                            Text(draw.title, style: DrawRef.h1),
                            Text(
                              l10n.drawsCardSubtitle(
                                draw.businessName ?? '',
                                draw.joinedCount,
                                l10n.drawsFreeEntry,
                              ),
                              style: DrawRef.caption,
                            ),
                            const SizedBox(height: 16),
                            for (final p in draw.prizes)
                              Container(
                                width: double.infinity,
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(14),
                                decoration: DrawRef.cardDecoration(),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.prizeLabel(p.rank),
                                      style: DrawRef.caption,
                                    ),
                                    Text(p.label, style: DrawRef.label),
                                  ],
                                ),
                              ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.verified_user_outlined,
                                    size: 16, color: DrawRef.muted),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () =>
                                        showDrawRulesSheet(context, draw.id),
                                    child: Text(
                                      '${l10n.drawsFairnessNote} ${l10n.drawsRulesLink}',
                                      style: DrawRef.caption,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (draw.type == 'vote_poll' &&
                                draw.voteOptions.isNotEmpty &&
                                voted)
                              ..._voteBars(l10n, draw),
                            if (draw.type == 'photo_contest' &&
                                _photos.isNotEmpty)
                              _photoGrid(),
                            const SizedBox(height: 20),
                            if (joined) ...[
                              DrawRefPrimaryButton(
                                label: l10n.drawsYoureIn,
                                onPressed: () => _openJoinedScreen(),
                              ),
                              if (draw.conditions.any((c) => c.kind == 'invite_friend')) ...[
                                const SizedBox(height: 16),
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.black12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.drawsInviteFriendsBonus,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      for (final c in draw.conditions.where(
                                        (c) => c.kind == 'invite_friend',
                                      ))
                                        ListTile(
                                          contentPadding: EdgeInsets.zero,
                                          title: Text(c.label),
                                          trailing: TextButton(
                                            onPressed: () => _handleCondition(c),
                                            child: Text(l10n.drawsInviteFriends),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                              if (draw.conditions.any((c) => !c.required))
                                Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: Text(
                                    l10n.drawsOptionalBonusHint,
                                    style: TextStyle(
                                      color: DrawRef.muted,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                            ] else if (_drawClosed) ...[
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: DrawRef.cardDecoration(),
                                child: Text(
                                  l10n.drawsHasEnded,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ] else if (isCreator) ...[
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: DrawRef.cardDecoration(),
                                child: Text(
                                  'This is your draw. Manage it from Business → Draws.',
                                  textAlign: TextAlign.center,
                                  style: DrawRef.label,
                                ),
                              ),
                            ] else ...[
                              DrawRefPrimaryButton(
                                label: draw.type == 'photo_contest'
                                    ? 'Complete steps to join'
                                    : l10n.drawsJoinDraw,
                                onPressed: () async {
                                  await Navigator.of(context).push(
                                    AppPageRoute(
                                      builder: (_) => UserDrawChecklistScreen(
                                        drawId: widget.drawId,
                                      ),
                                    ),
                                  );
                                  if (mounted) await _load();
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  List<Widget> _voteBars(AppLocalizations l10n, BusinessDraw draw) {
    final total = draw.voteOptions.fold<int>(
      0,
      (s, o) => s + ((o['votes'] as num?)?.toInt() ?? 0),
    );
    return [
      const SizedBox(height: 12),
      Text(
        draw.voteQuestion ?? l10n.drawsCastVote,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      for (final o in draw.voteOptions) ...[
        const SizedBox(height: 8),
        Text(o['label']?.toString() ?? ''),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: total > 0
              ? ((o['votes'] as num?)?.toInt() ?? 0) / total
              : 0,
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
          backgroundColor: Colors.black12,
          color: Colors.black,
        ),
        Text(
          total > 0
              ? '${((((o['votes'] as num?)?.toInt() ?? 0) / total) * 100).round()}%'
              : '0%',
          style: TextStyle(color: DrawRef.muted, fontSize: 12),
        ),
      ],
      const SizedBox(height: 8),
    ];
  }

  Widget _photoGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: _photos.length,
      itemBuilder: (context, i) {
        final p = _photos[i];
        return Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                p.photoUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const ColoredBox(
                  color: Color(0xFFEEEEEE),
                  child: Icon(Icons.image_not_supported_outlined),
                ),
              ),
            ),
            Positioned(
              right: 6,
              bottom: 6,
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  onTap: () async {
                    await _repo.votePhoto(p.id);
                    await _load();
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.favorite_border, size: 16),
                        const SizedBox(width: 4),
                        Text('${p.votes}'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _winBanner(AppLocalizations l10n, DrawWinner win) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.drawsCongratulations,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
          ),
          Text(l10n.drawsYouWonPrize(_ordinalRank(win.rank))),
          if (win.claimDeadline != null)
            Text(
              l10n.drawsClaimBefore(_formatDate(l10n, win.claimDeadline)),
              style: TextStyle(color: DrawRef.muted),
            ),
          if (win.claimCode.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              l10n.drawsShowCodeAt(
                _draw?.businessName ?? l10n.drawsTheBusiness,
              ),
              style: TextStyle(color: DrawRef.muted),
            ),
            Text(
              win.claimCode,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Share.share(
                      l10n.drawsShareWinMessage(
                        _draw?.title ?? l10n.drawsTypeFallback,
                        win.claimCode,
                      ),
                    );
                  },
                  child: Text(l10n.drawsShareMyWin),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(AppLocalizations l10n, DateTime? dt) =>
      dt == null ? l10n.drawsTba : '${dt.day} ${_month(dt.month)}';

  String _month(int m) => const [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ][m - 1];

  String _ordinalRank(int n) {
    if (n == 1) return '1st';
    if (n == 2) return '2nd';
    if (n == 3) return '3rd';
    return '${n}th';
  }
}