import 'package:flutter/material.dart';
import 'package:tapni_app/l10n/app_localizations.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/l10n/draw_localizations_ext.dart';
import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/repository/draw_repo.dart';
import 'package:tapni_app/screens/draws/business_draw_share_screen.dart';
import 'package:tapni_app/screens/draws/business_draw_winners_screen.dart';
import 'package:tapni_app/screens/draws/draw_name_picker_screen.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/draw_catalog.dart';
import 'package:tapni_app/utils/draw_errors.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/widgets/draw_preview_card.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';

class BusinessDrawDetailScreen extends StatefulWidget {
  const BusinessDrawDetailScreen({super.key, required this.drawId});

  final String drawId;

  @override
  State<BusinessDrawDetailScreen> createState() =>
      _BusinessDrawDetailScreenState();
}

class _BusinessDrawDetailScreenState extends State<BusinessDrawDetailScreen> {
  final _repo = DrawRepo();
  bool _loading = true;
  BusinessDraw? _draw;
  List<DrawRecentEntry> _recent = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final detail = await _repo.fetchBusinessDrawDetail(widget.drawId);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _draw = detail.draw;
      _recent = detail.recentEntries;
    });
  }

  Future<void> _deleteDraw() async {
    final draw = _draw;
    if (draw == null) return;
    final l10n = context.l10n;
    if (draw.isActive && draw.joinedCount > 0) {
      showAppToast(
        context,
        drawErrorMessage('DRAW_HAS_ENTRIES', null),
        kind: AppToastKind.error,
      );
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => DrawAlertDialog(
        title: const Text('Delete this draw?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final res = await _repo.deleteDraw(draw.id);
    if (!mounted) return;
    if (!res.success) {
      final code = res.data is Map ? res.data['code']?.toString() : null;
      showAppToast(
        context,
        drawErrorMessage(code, res.message),
        kind: AppToastKind.error,
      );
      return;
    }
    showAppToast(context, 'Draw deleted', kind: AppToastKind.success);
    Navigator.of(context).pop();
  }

  Future<void> _pickWinners() async {
    final l10n = context.l10n;
    final draw = _draw;
    if (draw == null) return;
    if (draw.joinedCount <= 0) {
      showAppToast(
        context,
        drawErrorMessage('DRAW_NO_ENTRIES', null),
        kind: AppToastKind.warning,
      );
      return;
    }
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => DrawAlertDialog(
        title: Text(l10n.drawsPickWinners),
        content: Text(
          'Pick winners from ${draw.joinedCount} '
          'joiner${draw.joinedCount == 1 ? '' : 's'}? This ends the draw.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.drawsPickWinners),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    if (draw.type == 'name_picker') {
      await Navigator.of(context).push(
        AppPageRoute(
          builder: (_) => DrawNamePickerScreen(drawId: draw.id),
        ),
      );
      if (mounted) _load();
      return;
    }
    List<String>? photoPickUserIds;
    if (draw.type == 'photo_contest') {
      final photos = await _repo.fetchPhotoEntries(draw.id);
      if (!mounted) return;
      if (photos.isEmpty) {
        showAppToast(
          context,
          l10n.drawsNoPhotoEntries,
          kind: AppToastKind.error,
        );
        return;
      }
      final selected = await showDialog<Set<String>>(
        context: context,
        builder: (ctx) {
          final picked = <String>{};
          return StatefulBuilder(
            builder: (context, setSt) => DrawAlertDialog(
              title: Text(l10n.drawsPickWinningPhotos),
              content: SizedBox(
                width: 320,
                height: 360,
                child: ListView.builder(
                  itemCount: photos.length,
                  itemBuilder: (_, i) {
                    final p = photos[i];
                    final on = picked.contains(p.id);
                    return CheckboxListTile(
                      value: on,
                      onChanged: (v) {
                        setSt(() {
                          if (v == true) {
                            picked.add(p.id);
                          } else {
                            picked.remove(p.id);
                          }
                        });
                      },
                      secondary: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.network(
                          p.photoUrl,
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const SizedBox(
                            width: 48,
                            height: 48,
                            child: Icon(Icons.image_not_supported_outlined),
                          ),
                        ),
                      ),
                      title: Text(p.userName),
                      subtitle: Text(l10n.drawsVotesCount(p.votes)),
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(l10n.cancel),
                ),
                TextButton(
                  onPressed: () =>
                      Navigator.pop(ctx, picked.isEmpty ? null : picked),
                  child: Text(l10n.drawsPickWinners),
                ),
              ],
            ),
          );
        },
      );
      if (selected == null || selected.isEmpty) return;
      photoPickUserIds = photos
          .where((e) => selected.contains(e.id) && e.userId.isNotEmpty)
          .map((e) => e.userId)
          .toList();
    }
    String? matchWinner;
    int? matchScoreHome;
    int? matchScoreAway;
    if (draw.type == 'match_predict') {
      final teams = draw.matchTeams.isNotEmpty
          ? draw.matchTeams
          : <String>['Team A', 'Team B'];
      final result = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (ctx) {
          String? selected = teams.first;
          final home = TextEditingController();
          final away = TextEditingController();
          return StatefulBuilder(
            builder: (context, setSt) => DrawAlertDialog(
              title: Text(l10n.drawsWinningTeam),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final t in teams)
                      RadioListTile<String>(
                        title: Text(t),
                        value: t,
                        groupValue: selected,
                        onChanged: (v) => setSt(() => selected = v),
                      ),
                    if (draw.matchCollectScore) ...[
                      TextField(
                        controller: home,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: l10n.drawsHomeScore,
                        ),
                      ),
                      TextField(
                        controller: away,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: l10n.drawsAwayScore,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(l10n.cancel),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, {
                    'team': selected,
                    if (draw.matchCollectScore) ...{
                      'scoreHome': int.tryParse(home.text.trim()),
                      'scoreAway': int.tryParse(away.text.trim()),
                    },
                  }),
                  child: Text(l10n.drawsPickWinners),
                ),
              ],
            ),
          );
        },
      );
      if (result != null) {
        matchWinner = result['team']?.toString();
        matchScoreHome = result['scoreHome'] as int?;
        matchScoreAway = result['scoreAway'] as int?;
      }
    }
    final res = await _repo.pickWinners(
      draw.id,
      matchWinner: matchWinner,
      matchScoreHome: matchScoreHome,
      matchScoreAway: matchScoreAway,
      photoPickUserIds: photoPickUserIds,
    );
    if (!mounted) return;
    if (res.success) {
      showAppToast(context, l10n.drawsWinnersPicked, kind: AppToastKind.success);
      _load();
    } else {
      final code = res.data is Map ? res.data['code']?.toString() : null;
      showAppToast(
        context,
        drawErrorMessage(code, res.message ?? l10n.drawsCouldNotPickWinners),
        kind: AppToastKind.error,
      );
    }
  }

  List<({String value, String label})> _ownerStats(
    BusinessDraw draw,
    AppLocalizations l10n,
  ) {
    final stats = <({String value, String label})>[
      (value: '${draw.joinedCount}', label: l10n.drawsPeopleJoined),
      (value: '${draw.totalEntries}', label: l10n.drawsTotalEntries),
      (value: '${draw.newFollowers}', label: l10n.drawsNewFollowers),
    ];
    if (draw.type == 'shop_visit' ||
        draw.conditions.any((c) => c.kind == 'qr_scan')) {
      stats.add(
        (value: '${draw.shopVisits}', label: l10n.drawsShopVisits),
      );
    }
    return stats;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draw = _draw;
    String _timeAgo(DateTime? t) {
      if (t == null) return '';
      final d = DateTime.now().difference(t);
      if (d.inMinutes < 60) return '${d.inMinutes}m';
      if (d.inHours < 48) return '${d.inHours}h';
      return '${d.inDays}d';
    }

    final title = draw != null && draw.winners.isNotEmpty
        ? l10n.drawsWinners
        : l10n.drawsDetailTitle;

    return Scaffold(
      backgroundColor: DrawRef.page,
      appBar: _loading
          ? null
          : DrawRefAppBar(
              title: title,
              onBack: () => Navigator.pop(context),
              trailing: draw == null
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.ios_share_rounded),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => BusinessDrawShareScreen(draw: draw),
                        ),
                      ),
                    ),
            ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : draw == null
              ? Center(child: Text(l10n.drawsNotFound))
              : Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: DrawRef.listPadding,
                        children: [
                          if (draw.winners.isEmpty) ...[
                            Text(draw.title, style: DrawRef.h1),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                _chip(drawTypeLabel(draw.type, l10n)),
                                if (draw.status == 'ended' || draw.isEnded) ...[
                                  const SizedBox(width: 6),
                                  _chip(l10n.drawsHubEnded, dark: true),
                                ],
                              ],
                            ),
                            const SizedBox(height: 16),
                          ],
                          if (draw.coverImage != null &&
                              draw.coverImage!.isNotEmpty) ...[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: AspectRatio(
                                aspectRatio: 16 / 9,
                                child: Image.network(
                                  draw.coverImage!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      const ColoredBox(color: DrawRef.fieldBg),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],
                          DrawStatGrid(stats: _ownerStats(draw, l10n)),
                          if (draw.winners.isEmpty) ...[
                            if (draw.prizes.isNotEmpty)
                              _section(l10n.drawsRulesPrizes, [
                                for (final p in draw.prizes)
                                  _line(
                                    Icons.emoji_events_outlined,
                                    '${p.rank}. ${p.label}',
                                  ),
                              ]),
                            if (draw.startsAt != null || draw.endsAt != null)
                              _section('Dates', [
                                if (draw.startsAt != null)
                                  _line(
                                    Icons.play_circle_outline_rounded,
                                    'Starts ${drawRefShortDate(draw.startsAt!.toLocal())}',
                                  ),
                                if (draw.endsAt != null)
                                  _line(
                                    Icons.event_outlined,
                                    'Ends ${drawRefShortDate(draw.endsAt!.toLocal(), withTime: true)}',
                                  ),
                              ]),
                            if (draw.conditions.isNotEmpty)
                              _section(l10n.drawsRulesEntrySteps, [
                                for (final c in draw.conditions)
                                  _line(
                                    c.required
                                        ? Icons.check_circle_outline_rounded
                                        : Icons.add_circle_outline_rounded,
                                    c.label,
                                  ),
                              ]),
                          ],
                          if (_recent.isNotEmpty && draw.winners.isEmpty) ...[
                            const SizedBox(height: 20),
                            Text(l10n.drawsRecentEntries, style: DrawRef.h2),
                            const SizedBox(height: 8),
                            for (final e in _recent) _entryRow(e, _timeAgo(e.joinedAt)),
                          ],
                          if (draw.winners.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            const Icon(Icons.emoji_events_outlined, size: 48),
                            Text(
                              l10n.drawsWinnersPickedTitle(draw.winners.length),
                              textAlign: TextAlign.center,
                              style: DrawRef.h1.copyWith(fontSize: 22),
                            ),
                            Text(
                              l10n.drawsWinnersPickedSubtitle(draw.totalEntries),
                              textAlign: TextAlign.center,
                              style: DrawRef.caption,
                            ),
                            const SizedBox(height: 16),
                            for (final w in draw.winners) _winnerRow(w),
                          ],
                        ],
                      ),
                    ),
                    if (draw.winners.isEmpty)
                      Padding(
                        padding: DrawRef.footerPadding,
                        child: Column(
                          children: [
                            DrawRefPrimaryButton(
                              label: l10n.drawsPickWinners,
                              onPressed: draw.joinedCount > 0 ? _pickWinners : null,
                            ),
                            const SizedBox(height: 10),
                            DrawRefOutlineButton(
                              label: l10n.drawsEndEarly,
                              onPressed: !draw.isActive
                                  ? null
                                  : () async {
                                      final ok = await showDialog<bool>(
                                        context: context,
                                        builder: (ctx) => DrawAlertDialog(
                                          title: Text(l10n.drawsEndEarly),
                                          content:
                                              Text(l10n.drawsEndEarlyConfirm),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(ctx, false),
                                              child: Text(l10n.cancel),
                                            ),
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(ctx, true),
                                              child: Text(l10n.drawsEndEarly),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (ok != true) return;
                                      final res = await _repo.endDraw(draw.id);
                                      if (mounted && res.success) _load();
                                    },
                            ),
                            const SizedBox(height: 4),
                            TextButton(
                              onPressed: _deleteDraw,
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.red.shade700,
                                textStyle: DrawRef.button(size: 14),
                              ),
                              child: const Text('Delete draw'),
                            ),
                          ],
                        ),
                      )
                    else
                      Padding(
                        padding: DrawRef.footerPadding,
                        child: Column(
                          children: [
                            DrawRefPrimaryButton(
                              label: l10n.drawsMarkGiven,
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => BusinessDrawWinnersScreen(
                                    drawId: draw.id,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            DrawRefOutlineButton(
                              label: l10n.drawsShareDraw,
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      BusinessDrawShareScreen(draw: draw),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
    );
  }

  Widget _chip(String text, {bool dark = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: dark ? Colors.black : DrawRef.fieldBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: DrawRef.caption.copyWith(
          fontWeight: FontWeight.w700,
          color: dark ? Colors.white : Colors.black87,
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> lines) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: DrawRef.h2),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: DrawRef.cardDecoration(),
            child: Column(children: lines),
          ),
        ],
      ),
    );
  }

  Widget _line(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: DrawRef.muted),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: DrawRef.label)),
        ],
      ),
    );
  }

  Widget _entryRow(DrawRecentEntry e, String ago) {
    final name = e.userName;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          DrawAvatar(name: name, photoUrl: e.userPhoto, radius: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(e.userName, style: DrawRef.label),
                Text(
                  '#${e.entryNumber.toString().padLeft(4, '0')} · ${e.ticketCount} ${e.ticketCount == 1 ? 'entry' : 'entries'}',
                  style: DrawRef.caption,
                ),
              ],
            ),
          ),
          Text(ago, style: DrawRef.caption),
        ],
      ),
    );
  }

  Widget _winnerRow(DrawWinner w) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: DrawRef.fieldBg,
        borderRadius: BorderRadius.circular(DrawRef.radius),
      ),
      child: Row(
        children: [
          DrawAvatar(
            name: w.userName ?? '',
            photoUrl: w.userPhoto,
            radius: 18,
            background: Colors.white,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              (w.userName ?? '').isNotEmpty ? w.userName! : 'Winner',
              style: DrawRef.label,
            ),
          ),
          Text(
            '#${w.entryNumber.toString().padLeft(4, '0')}',
            style: DrawRef.caption,
          ),
          const SizedBox(width: 12),
          Text(
            w.claimStatus == 'claimed' ? 'Claimed' : 'Waiting',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}