import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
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
import 'package:tapni_app/utils/open_and_return.dart';
import 'package:tapni_app/screens/draws/user_draw_joined_screen.dart';
import 'package:tapni_app/screens/draws/user_draw_match_screen.dart';
import 'package:tapni_app/screens/draws/user_draw_quiz_screen.dart';
import 'package:tapni_app/screens/draws/user_draw_vote_screen.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/photos_helper.dart';
import 'package:tapni_app/utils/draw_deep_link.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/widgets/draw_link_picker.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';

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
    return t == 'match_predict' ||
        t == 'quiz' ||
        t == 'vote_poll' ||
        t == 'photo_contest';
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
      case 'photo_contest':
        return _isDone('__photo__');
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
        final link = await pickDrawConditionLink(context, c);
        if (link == null) return;
        if (await openLinkAndWaitForReturn(link) && mounted) {
          await _completeCondition(c);
        }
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
            return DrawAlertDialog(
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
            return DrawAlertDialog(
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

  Future<void> _uploadPhoto() async {
    if (!await PhotosHelper.ensurePickFromGallery()) return;
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 82,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    final res = await _repo.completeCondition(
      widget.drawId,
      conditionId: '__photo__',
      payload: {'photoUrl': 'data:image/jpeg;base64,${base64Encode(bytes)}'},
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
      case 'photo_contest':
        await _uploadPhoto();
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
      case 'photo_contest':
        return 'Upload your photo';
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
                                style: DrawRef.h2,
                              ),
                              const SizedBox(height: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: _stepsTotal > 0
                                      ? (_stepsDone / _stepsTotal)
                                          .clamp(0.0, 1.0)
                                      : 0,
                                  minHeight: 6,
                                  backgroundColor: DrawRef.fieldBg,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(height: 16),
                              if (_needsTypeStep)
                                _row(
                                  l10n,
                                  title: _typeLabel(l10n),
                                  done: _typeDone,
                                  onAction: _openTypeScreen,
                                  actionLabel: draw?.type == 'photo_contest'
                                      ? 'Upload'
                                      : null,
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
                                Text(l10n.drawsBonusChances, style: DrawRef.h2),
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
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      decoration: DrawRef.cardDecoration(),
      child: Row(
        children: [
          Icon(
            done ? Icons.check_circle_rounded : Icons.circle_outlined,
            size: 22,
            color: done ? Colors.green : DrawRef.muted,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: DrawRef.body),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle, style: DrawRef.caption),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (done)
            Text(
              l10n.drawsDoneLabel,
              style: DrawRef.caption.copyWith(
                color: Colors.green.shade700,
                fontWeight: FontWeight.w700,
              ),
            )
          else
            DrawPillButton(
              label: actionLabel ??
                  (scan
                      ? l10n.drawsScan
                      : invite
                          ? l10n.drawsInviteFriends
                          : l10n.drawsOpen),
              onPressed: onAction,
            ),
        ],
      ),
    );
  }

  String _actionForCondition(DrawCondition c, AppLocalizations l10n) {
    if (c.kind == 'qr_scan') return l10n.drawsScan;
    if (c.kind == 'invite_friend') return 'Invite';
    if (c.kind == 'follow_barqody') return 'Follow';
    if (c.kind.startsWith('open_')) return 'Visit';
    return l10n.drawsOpen;
  }
}