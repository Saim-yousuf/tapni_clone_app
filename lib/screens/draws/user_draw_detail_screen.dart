import 'package:flutter/material.dart';

import 'package:share_plus/share_plus.dart';
import 'package:tapni_app/services/chat_share.dart';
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
import 'package:tapni_app/utils/open_and_return.dart';
import 'package:tapni_app/utils/draw_qr_parser.dart';
import 'package:tapni_app/widgets/cached_app_image.dart';
import 'package:tapni_app/widgets/draw_countdown.dart';
import 'package:tapni_app/widgets/draw_preview_card.dart';
import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/repository/draw_repo.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/widgets/draw_link_picker.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';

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
        final link = await pickDrawConditionLink(context, c);
        if (link == null) return;
        if (await openLinkAndWaitForReturn(link) && mounted) {
          await _completeCondition(c);
        }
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
            return DrawAlertDialog(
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
            return DrawAlertDialog(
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
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _load,
                        child: ListView(
                          padding: EdgeInsets.zero,
                          children: [
                            _hero(l10n, draw),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                DrawRef.padH,
                                16,
                                DrawRef.padH,
                                20,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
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
                                  Text(draw.title, style: DrawRef.h1),
                                  const SizedBox(height: 10),
                                  _organizer(l10n, draw),
                                  const SizedBox(height: 16),
                                  _facts(l10n, draw),
                                  if (draw.prizes.isNotEmpty) ...[
                                    _heading(l10n.drawsRulesPrizes),
                                    for (final p in draw.prizes)
                                      _prizeTile(l10n, p),
                                  ],
                                  if (draw.conditions.isNotEmpty) ...[
                                    _heading('How to enter'),
                                    _steps(draw),
                                  ],
                                  if (draw.type == 'vote_poll' &&
                                      draw.voteOptions.isNotEmpty &&
                                      voted)
                                    ..._voteBars(l10n, draw),
                                  if (draw.type == 'photo_contest' &&
                                      _photos.isNotEmpty) ...[
                                    const SizedBox(height: 16),
                                    _photoGrid(),
                                  ],
                                  if (joined &&
                                      !_drawClosed &&
                                      draw.conditions.any(
                                        (c) => c.kind == 'invite_friend',
                                      )) ...[
                                    const SizedBox(height: 12),
                                    for (final c in draw.conditions.where(
                                      (c) => c.kind == 'invite_friend',
                                    ))
                                      DrawRefOutlineButton(
                                        label: l10n.drawsInviteFriends,
                                        icon: Icons.person_add_alt_1_outlined,
                                        onPressed: () => _handleCondition(c),
                                      ),
                                  ],
                                  const SizedBox(height: 16),
                                  GestureDetector(
                                    onTap: () =>
                                        showDrawRulesSheet(context, draw.id),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.verified_user_outlined,
                                          size: 16,
                                          color: DrawRef.muted,
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            '${l10n.drawsFairnessNote} ${l10n.drawsRulesLink}',
                                            style: DrawRef.caption,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: DrawRef.footerPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _footer(l10n, draw, joined, isCreator),
                            const SizedBox(height: 10),
                            TextButton(
                              onPressed: () => ChatShare.sendCard(
                                context,
                                kind: 'draw',
                                refId: draw.id,
                                snapshot: ChatShare.drawSnapshot(draw),
                              ),
                              child: const Text('Send in chat'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _hero(AppLocalizations l10n, BusinessDraw draw) {
    final own = draw.coverImage?.trim() ?? '';
    final url = own.isNotEmpty ? own : (draw.businessCover?.trim() ?? '');
    const placeholder = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2E2E32), Color(0xFF000000)],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.card_giftcard_rounded,
          size: 56,
          color: Colors.white38,
        ),
      ),
    );
    return SizedBox(
      height: 250,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (url.isEmpty)
            placeholder
          else
            CachedAppImage(url: url, error: placeholder),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.center,
                colors: [Colors.black45, Colors.transparent],
              ),
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            top: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    _heroButton(
                      Icons.arrow_back_rounded,
                      () => Navigator.pop(context),
                    ),
                    const Spacer(),
                    _heroButton(Icons.flag_outlined, _report),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: DrawRef.padH,
            bottom: 14,
            child: DrawEndsBadge(
              endsAt: draw.endsAt,
              l10n: l10n,
              compact: false,
              status: _drawClosed ? 'ended' : draw.status,
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, size: 20, color: Colors.black),
        ),
      ),
    );
  }

  Widget _organizer(AppLocalizations l10n, BusinessDraw draw) {
    return Row(
      children: [
        DrawAvatar(
          name: draw.businessName ?? '',
          photoUrl: draw.businessPhoto,
          radius: 20,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(draw.businessName ?? '', style: DrawRef.label),
              Text('Free entry', style: DrawRef.caption),
            ],
          ),
        ),
      ],
    );
  }

  Widget _facts(AppLocalizations l10n, BusinessDraw draw) {
    final end = draw.endsAt?.toLocal();
    return DrawStatGrid(
      stats: [
        (
          value: end == null ? 'Open' : _formatDate(l10n, end),
          label: _drawClosed
              ? 'Ended'
              : end == null
                  ? 'No end date'
                  : 'Ends',
        ),
        (value: '${draw.joinedCount}', label: 'Joined'),
        (
          value: '${draw.winnerCount}',
          label: draw.winnerCount == 1 ? 'Winner' : 'Winners',
        ),
      ],
    );
  }

  Widget _heading(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Text(title, style: DrawRef.h2),
    );
  }

  Widget _prizeTile(AppLocalizations l10n, DrawPrize prize) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: DrawRef.cardDecoration(),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: Color(0xFFFFF4D6),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.emoji_events_rounded,
              size: 22,
              color: Color(0xFFB7791F),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.prizeLabel(prize.rank), style: DrawRef.caption),
                const SizedBox(height: 2),
                Text(prize.label, style: DrawRef.body),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _steps(BusinessDraw draw) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: DrawRef.cardDecoration(),
      child: Column(
        children: [
          for (var i = 0; i < draw.conditions.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor:
                        _completed.contains(draw.conditions[i].id)
                            ? Colors.green
                            : Colors.black,
                    child: _completed.contains(draw.conditions[i].id)
                        ? const Icon(
                            Icons.check_rounded,
                            size: 14,
                            color: Colors.white,
                          )
                        : Text(
                            '${i + 1}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(draw.conditions[i].label, style: DrawRef.body),
                  ),
                  if (!draw.conditions[i].required)
                    Text('Bonus', style: DrawRef.caption),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _footer(
    AppLocalizations l10n,
    BusinessDraw draw,
    bool joined,
    bool isCreator,
  ) {
    if (joined && _drawClosed) {
      return DrawRefOutlineButton(
        label: 'View my entry',
        onPressed: () => _openJoinedScreen(),
      );
    }
    if (joined) {
      return DrawRefPrimaryButton(
        label: l10n.drawsYoureIn,
        onPressed: () => _openJoinedScreen(),
      );
    }
    if (_drawClosed) {
      return DrawInfoBox(
        icon: Icons.event_busy_outlined,
        text: l10n.drawsHasEnded,
      );
    }
    if (isCreator) {
      return const DrawInfoBox(
        icon: Icons.storefront_outlined,
        text: 'This is your draw. Manage it from Business → Draws.',
      );
    }
    return DrawRefPrimaryButton(
      label: draw.type == 'photo_contest'
          ? 'Upload photo to join'
          : l10n.drawsJoinDraw,
      onPressed: () async {
        await Navigator.of(context).push(
          AppPageRoute(
            builder: (_) => UserDrawChecklistScreen(drawId: widget.drawId),
          ),
        );
        if (mounted) await _load();
      },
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
    final claimed = win.claimStatus == 'claimed';
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(DrawRef.radius),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.emoji_events_rounded,
              color: Color(0xFFB7791F),
              size: 26,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.drawsYouWonPrize(_ordinalRank(win.rank)),
                  style: DrawRef.label,
                ),
                const SizedBox(height: 2),
                Text(
                  claimed
                      ? l10n.drawsPrizeClaimedSuccess
                      : win.claimDeadline != null
                          ? l10n.drawsClaimBefore(
                              _formatDate(l10n, win.claimDeadline),
                            )
                          : l10n.drawsShowCodeAt(
                              _draw?.businessName ?? l10n.drawsTheBusiness,
                            ),
                  style: DrawRef.caption,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: DrawRef.muted),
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