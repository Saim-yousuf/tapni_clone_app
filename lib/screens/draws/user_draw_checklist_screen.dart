import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tapni_app/l10n/app_localizations.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/l10n/draw_localizations_ext.dart';
import 'package:tapni_app/l10n/draw_localizations_ext.dart';
import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/repository/draw_repo.dart';
import 'package:tapni_app/screens/draws/draw_order_picker_sheet.dart';
import 'package:tapni_app/screens/draws/draw_qr_scan_page.dart';
import 'package:tapni_app/utils/draw_deep_link.dart';
import 'package:tapni_app/screens/draws/user_draw_joined_screen.dart';
import 'package:tapni_app/screens/draws/user_draw_match_screen.dart';
import 'package:tapni_app/screens/draws/user_draw_quiz_screen.dart';
import 'package:tapni_app/screens/draws/user_draw_vote_screen.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/draw_deep_link.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';
import 'package:url_launcher/url_launcher.dart';

/// PDF checklist: progress, required/bonus steps, join CTA.
class UserDrawChecklistScreen extends StatefulWidget {
  const UserDrawChecklistScreen({super.key, required this.drawId});

  final String drawId;

  @override
  State<UserDrawChecklistScreen> createState() =>
      _UserDrawChecklistScreenState();
}

class _UserDrawChecklistScreenState extends State<UserDrawChecklistScreen> {
  final _repo = DrawRepo();
  bool _loading = true;
  String? _error;
  BusinessDraw? _draw;
  DrawParticipation? _participation;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await _repo.fetchPublicDraw(widget.drawId);
      if (!mounted) return;
      setState(() {
        _loading = false;
        _draw = res.draw;
        _participation = res.participation;
        if (res.draw == null) _error = context.l10n.drawsNotFound;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  Set<String> get _completed =>
      _participation?.completedConditions.toSet() ?? {};

  bool _isDone(String id) => _completed.contains(id);

  bool get _needsTypeStep {
    final t = _draw?.type ?? '';
    return t == 'match_predict' || t == 'quiz' || t == 'vote_poll';
  }

  bool get _typeDone {
    final d = _draw;
    if (d == null) return false;
    switch (d.type) {
      case 'match_predict':
        return _isDone('__predicted__');
      case 'quiz':
        return _isDone('__quiz_correct__');
      case 'vote_poll':
        return _isDone('__voted__');
      default:
        return true;
    }
  }

  int get _requiredTotal =>
      _draw?.conditions.where((c) => c.required).length ?? 0;

  int get _requiredDone {
    final draw = _draw;
    if (draw == null) return 0;
    return draw.conditions
        .where((c) => c.required && _isDone(c.id))
        .length;
  }

  int get _stepsTotal => _requiredTotal + (_needsTypeStep ? 1 : 0);

  int get _stepsDone =>
      _requiredDone + (_needsTypeStep && _typeDone ? 1 : 0);

  int get _stepsLeft => (_stepsTotal - _stepsDone).clamp(0, _stepsTotal);

  bool get _drawClosed {
    final draw = _draw;
    if (draw == null) return true;
    if (draw.status == 'ended') return true;
    final end = draw.endsAt;
    return end != null && end.isBefore(DateTime.now());
  }

  bool get _canJoin {
    if (_drawClosed || (_participation?.hasJoined ?? false)) return false;
    final server = _participation?.canJoin;
    if (server != null) return server;
    return _stepsLeft == 0;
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
          AppPageRoute(builder: (_) => const DrawQrScanPage()),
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
            return AlertDialog(
              title: Text(ctx.l10n.drawsEnterCode),
              content: TextField(controller: ctrl),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(ctx.l10n.cancel),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
                  child: Text(ctx.l10n.drawsOk),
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
        final draw = _draw;
        final bid = draw?.businessId ?? '';
        if (bid.isNotEmpty) {
          final picked = await showDrawOrderPickerSheet(
            context,
            businessId: bid,
          );
          if (picked != null) {
            await _completeCondition(
              c,
              payload: {
                if (picked.hasToken) 'tokenNumber': picked.tokenNumber,
                'orderId': picked.id,
              },
            );
          }
          return;
        }
        final orderId = await showDialog<String>(
          context: context,
          builder: (ctx) {
            final ctrl = TextEditingController();
            return AlertDialog(
              title: Text(ctx.l10n.drawsOrderIdTitle),
              content: TextField(
                controller: ctrl,
                decoration: InputDecoration(
                  hintText: ctx.l10n.drawsOrderIdHint,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(ctx.l10n.cancel),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
                  child: Text(ctx.l10n.drawsVerify),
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

  Future<void> _openTypeScreen() async {
    final draw = _draw;
    if (draw == null || !mounted) return;
    bool? ok;
    switch (draw.type) {
      case 'match_predict':
        ok = await Navigator.of(context).push<bool>(
          AppPageRoute(builder: (_) => UserDrawMatchScreen(draw: draw)),
        );
      case 'quiz':
        ok = await Navigator.of(context).push<bool>(
          AppPageRoute(builder: (_) => UserDrawQuizScreen(draw: draw)),
        );
      case 'vote_poll':
        ok = await Navigator.of(context).push<bool>(
          AppPageRoute(
            builder: (_) => UserDrawVoteScreen(
              draw: draw,
              showLiveResults: _isDone('__voted__'),
            ),
          ),
        );
      default:
        break;
    }
    if (ok == true) await _load();
  }

  Future<void> _join() async {
    final draw = _draw;
    if (draw == null || !_canJoin) return;
    final res = await _repo.joinDraw(widget.drawId);
    if (!mounted) return;
    if (res.success) {
      await Navigator.of(context).pushReplacement(
        AppPageRoute(
          builder: (_) => UserDrawJoinedScreen(
            drawId: widget.drawId,
            title: draw.title,
            initialEntryNumber: res.entryNumber,
            initialTicketCount: res.ticketCount,
            endsAt: res.endsAt ?? draw.endsAt,
          ),
        ),
      );
    } else {
      showAppToast(
        context,
        res.message ?? context.l10n.drawsCouldNotJoin,
        kind: AppToastKind.error,
      );
    }
  }

  String _typeLabel(AppLocalizations l10n) {
    switch (_draw?.type) {
      case 'match_predict':
        return l10n.drawsTypeEntryMatch;
      case 'quiz':
        return l10n.drawsTypeEntryQuiz;
      case 'vote_poll':
        return l10n.drawsTypeEntryVote;
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draw = _draw;

    return Scaffold(
      backgroundColor: DrawRef.page,
      appBar: DrawRefAppBar(
        title: draw?.title ?? l10n.drawsChecklistTitle,
        onBack: () => Navigator.pop(context),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error!),
                        TextButton(
                          onPressed: _load,
                          child: Text(l10n.retry),
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: _load,
                          child: ListView(
                            padding: DrawRef.listPadding,
                            children: [
                              Text(
                                l10n.drawsProgressLabel(
                                  _stepsDone,
                                  _stepsTotal,
                                ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 16),
                              if (_needsTypeStep)
                                _row(
                                  l10n,
                                  title: _typeLabel(l10n),
                                  done: _typeDone,
                                  onAction: _openTypeScreen,
                                ),
                              for (final c in draw!.conditions
                                  .where((c) => c.required))
                                _row(
                                  l10n,
                                  title: c.label,
                                  done: _isDone(c.id),
                                  onAction: () => _handleCondition(c),
                                  actionLabel: _actionForCondition(c, l10n),
                                ),
                              if (draw.conditions
                                  .where((c) => !c.required)
                                  .isNotEmpty) ...[
                                const SizedBox(height: 20),
                                Text(
                                  l10n.drawsBonusChances,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                for (final c in draw.conditions
                                    .where((c) => !c.required))
                                  _row(
                                    l10n,
                                    title: c.label,
                                    subtitle: c.bonusEntries > 0
                                        ? '+${c.bonusEntries} entry'
                                        : null,
                                    done: _isDone(c.id),
                                    onAction: () => _handleCondition(c),
                                    actionLabel: _actionForCondition(c, l10n),
                                  ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: DrawRef.footerPadding,
                        child: DrawRefPrimaryButton(
                          label: l10n.drawsJoinButtonLabel(
                            canJoin: _canJoin,
                            stepsLeft: _stepsLeft,
                          ),
                          onPressed: _canJoin ? _join : null,
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }

  Widget _row(
    AppLocalizations l10n, {
    required String title,
    String? subtitle,
    required bool done,
    required VoidCallback onAction,
    bool scan = false,
    bool invite = false,
    String? actionLabel,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: done
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.drawsDoneLabel,
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.check_circle, color: Colors.green, size: 20),
              ],
            )
          : TextButton(
              onPressed: onAction,
              child: Text(
                actionLabel ??
                    (scan
                        ? l10n.drawsScan
                        : invite
                            ? l10n.drawsInviteFriends
                            : l10n.drawsOpen),
              ),
            ),
    );
  }

  String _actionForCondition(DrawCondition c, AppLocalizations l10n) {
    if (c.kind == 'qr_scan') return l10n.drawsScan;
    if (c.kind == 'invite_friend') return l10n.drawsInviteFriends;
    if (c.kind.startsWith('open_')) return 'Visit';
    return l10n.drawsOpen;
  }
}