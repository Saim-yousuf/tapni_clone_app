import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/l10n/draw_localizations_ext.dart';
import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/repository/draw_repo.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';

/// PDF page 10 — Match predict entry.
class UserDrawMatchScreen extends StatefulWidget {
  const UserDrawMatchScreen({super.key, required this.draw});

  final BusinessDraw draw;

  @override
  State<UserDrawMatchScreen> createState() => _UserDrawMatchScreenState();
}

class _UserDrawMatchScreenState extends State<UserDrawMatchScreen> {
  final _repo = DrawRepo();
  String? _selected;
  final _home = TextEditingController();
  final _away = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final teams = widget.draw.matchTeams;
    if (teams.isNotEmpty) _selected = teams.first;
  }

  @override
  void dispose() {
    _home.dispose();
    _away.dispose();
    super.dispose();
  }

  bool get _closed {
    final start = widget.draw.matchStartsAt;
    return start != null && !start.isAfter(DateTime.now());
  }

  String _matchDayTime(DateTime? dt) {
    if (dt == null) return context.l10n.drawsTba;
    final l10n = context.l10n;
    final day = DateFormat('EEEE').format(dt);
    final time = DateFormat.jm().format(dt);
    return '$day, $time';
  }

  Future<void> _submit() async {
    if (_busy || _closed) return;
    final team = _selected;
    if (team == null || team.isEmpty) return;
    setState(() => _busy = true);
    final payload = <String, dynamic>{
      'team': team,
      if (widget.draw.matchCollectScore) ...{
        'scoreHome': int.tryParse(_home.text.trim()),
        'scoreAway': int.tryParse(_away.text.trim()),
      },
    };
    final res = await _repo.completeCondition(
      widget.draw.id,
      conditionId: '__predict__',
      payload: payload,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (res.success) {
      Navigator.pop(context, true);
    } else {
      showAppToast(
        context,
        res.message ?? context.l10n.drawsCouldNotUpdate,
        kind: AppToastKind.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draw = widget.draw;
    final teams = draw.matchTeams.isNotEmpty
        ? draw.matchTeams
        : <String>['Team A', 'Team B'];
    return Scaffold(
      backgroundColor: DrawRef.page,
      appBar: DrawRefAppBar(
        title: draw.matchTitle ?? l10n.drawsWhoWillWin,
        onBack: () => Navigator.pop(context),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: DrawRef.fieldBg,
                borderRadius: BorderRadius.circular(DrawRef.radius),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _matchDayTime(draw.matchStartsAt),
                    style: DrawRef.caption,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    draw.matchTitle ?? draw.title,
                    style: DrawRef.h1,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(l10n.drawsWhoWillWin, style: DrawRef.h2),
            const SizedBox(height: 12),
            for (final t in teams)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: _selected == t ? Colors.black : DrawRef.fieldBg,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _closed ? null : () => setState(() => _selected = t),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Text(
                        t,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: _selected == t ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            if (draw.matchCollectScore) ...[
              const SizedBox(height: 16),
              Text(l10n.drawsScoreOptional, style: DrawRef.label),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _home,
                      enabled: !_closed,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: teams.isNotEmpty ? teams[0] : l10n.drawsHomeScore,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _away,
                      enabled: !_closed,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText:
                            teams.length > 1 ? teams[1] : l10n.drawsAwayScore,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            Text(
              _closed ? l10n.drawsPredictionsClosed : l10n.drawsMatchPredictClosesNote,
              style: TextStyle(color: DrawRef.muted, height: 1.35),
            ),
            const SizedBox(height: 24),
            DrawRefPrimaryButton(
              label: l10n.drawsSubmitMyPick,
              loading: _busy,
              onPressed: _closed || _busy ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}