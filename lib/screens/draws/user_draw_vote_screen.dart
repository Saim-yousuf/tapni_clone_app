import 'package:flutter/material.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/l10n/draw_localizations_ext.dart';
import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/repository/draw_repo.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';

class UserDrawVoteScreen extends StatefulWidget {
  const UserDrawVoteScreen({
    super.key,
    required this.draw,
    this.showLiveResults = false,
  });

  final BusinessDraw draw;
  final bool showLiveResults;

  @override
  State<UserDrawVoteScreen> createState() => _UserDrawVoteScreenState();
}

class _UserDrawVoteScreenState extends State<UserDrawVoteScreen> {
  final _repo = DrawRepo();
  bool _busy = false;
  bool _loading = false;

  int get _totalVotes => widget.draw.voteOptions.fold<int>(
        0,
        (s, o) => s + ((o['votes'] as num?)?.toInt() ?? 0),
      );

  Future<void> _reloadDraw() async {
    setState(() => _loading = true);
    final res = await _repo.fetchPublicDraw(widget.draw.id);
    if (!mounted) return;
    setState(() => _loading = false);
    if (res.draw != null) {
      setState(() {});
    }
  }

  Future<void> _vote(String optionId) async {
    if (_busy) return;
    setState(() => _busy = true);
    final res = await _repo.completeCondition(
      widget.draw.id,
      conditionId: '__vote__',
      payload: {'optionId': optionId},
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
    final total = _totalVotes;

    return Scaffold(
      backgroundColor: DrawRef.page,
      appBar: DrawRefAppBar(
        title: l10n.drawsTypeEntryVote,
        onBack: () => Navigator.pop(context),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _reloadDraw,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: DrawRef.listPadding,
                  children: [
                    Text(
                      draw.voteQuestion ?? l10n.drawsCastVote,
                      style: DrawRef.h1,
                    ),
                    const SizedBox(height: 8),
                    Text(l10n.drawsVoteEveryoneNote, style: DrawRef.caption),
                    const SizedBox(height: 20),
                    ...draw.voteOptions.map((o) {
                      final id = o['id']?.toString() ?? '';
                      final label = o['label']?.toString() ?? '';
                      final votes = (o['votes'] as num?)?.toInt() ?? 0;
                      final pct = total > 0 ? votes / total : 0.0;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: DrawRef.cardDecoration(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(label, style: DrawRef.body),
                                ),
                                const SizedBox(width: 10),
                                DrawPillButton(
                                  label: l10n.drawsVote,
                                  onPressed: _busy ? null : () => _vote(id),
                                ),
                              ],
                            ),
                            if (widget.showLiveResults) ...[
                              const SizedBox(height: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: pct,
                                  minHeight: 8,
                                  backgroundColor: DrawRef.fieldBg,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                total > 0 ? '${(pct * 100).round()}%' : '0%',
                                style: DrawRef.caption,
                              ),
                            ],
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
      ),
    );
  }
}