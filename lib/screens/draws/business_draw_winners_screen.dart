import 'package:flutter/material.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/l10n/draw_localizations_ext.dart';
import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/repository/draw_repo.dart';
import 'package:tapni_app/utils/draw_errors.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';

/// PDF: Winners screen — trophy, list with claim status, bottom actions.
class BusinessDrawWinnersScreen extends StatefulWidget {
  const BusinessDrawWinnersScreen({super.key, required this.drawId});

  final String drawId;

  @override
  State<BusinessDrawWinnersScreen> createState() =>
      _BusinessDrawWinnersScreenState();
}

class _BusinessDrawWinnersScreenState extends State<BusinessDrawWinnersScreen> {
  final _repo = DrawRepo();
  BusinessDraw? _draw;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final d = await _repo.fetchBusinessDraw(widget.drawId);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _draw = d;
    });
  }

  Future<void> _markNextWaiting(BusinessDraw draw) async {
    final w = draw.winners.firstWhere((e) => e.claimStatus == 'waiting');
    final codeCtrl = TextEditingController();
  final code = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Mark prize given'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              w.userName?.trim().isNotEmpty == true
                  ? w.userName!
                  : 'Winner #${w.entryNumber.toString().padLeft(4, '0')}',
            ),
            if (w.userPhone?.trim().isNotEmpty == true) ...[
              const SizedBox(height: 4),
              Text(w.userPhone!, style: DrawRef.caption),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: codeCtrl,
              decoration: const InputDecoration(
                labelText: 'Winner claim code',
              ),
              textCapitalization: TextCapitalization.characters,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, codeCtrl.text.trim()),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (code == null || code.isEmpty || !mounted) return;
    final res = await _repo.markWinnerClaimed(draw.id, w.rank, claimCode: code);
    if (!mounted) return;
    if (res.success) {
      showAppToast(context, 'Marked as given', kind: AppToastKind.success);
      _load();
    } else {
      final errCode = res.data is Map ? res.data['code']?.toString() : null;
      showAppToast(
        context,
        drawErrorMessage(errCode, res.message),
        kind: AppToastKind.error,
      );
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'claimed':
        return 'Claimed';
      case 'waiting':
        return 'Waiting';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draw = _draw;
    return Scaffold(
      backgroundColor: DrawRef.page,
      appBar: DrawRefAppBar(
        title: l10n.drawsWinners,
        onBack: () => Navigator.pop(context),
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
                          const Icon(
                            Icons.emoji_events_outlined,
                            size: 56,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.drawsWinnersPickedTitle(draw.winners.length),
                            textAlign: TextAlign.center,
                            style: DrawRef.h1.copyWith(fontSize: 24),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.drawsWinnersPickedSubtitle(draw.totalEntries),
                            textAlign: TextAlign.center,
                            style: DrawRef.caption,
                          ),
                          const SizedBox(height: 24),
                          for (final w in draw.winners)
                            _winnerRow(w),
                        ],
                      ),
                    ),
                    Padding(
                      padding: DrawRef.footerPadding,
                      child: Column(
                        children: [
                          DrawRefPrimaryButton(
                            label: l10n.drawsMarkGiven,
                            onPressed: draw.winners.any((w) => w.claimStatus == 'waiting')
                                ? () => _markNextWaiting(draw)
                                : null,
                          ),
                          const SizedBox(height: 10),
                          DrawRefOutlineButton(
                            label: l10n.drawsBackup,
                            onPressed: draw.winners.any((w) => w.claimStatus == 'waiting')
                                ? () async {
                                    final w = draw.winners.firstWhere(
                                      (e) => e.claimStatus == 'waiting',
                                    );
                                    await _repo.pickBackupWinner(draw.id, w.rank);
                                    if (mounted) _load();
                                  }
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _winnerRow(DrawWinner w) {
    final name = w.userName ?? '';
    final initial =
        name.isNotEmpty ? name.substring(0, 1).toUpperCase() : '#';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: DrawRef.fieldBg,
        borderRadius: BorderRadius.circular(DrawRef.radius),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.white,
            child: Text(initial, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isNotEmpty ? name : 'Winner',
                  style: DrawRef.label,
                ),
                Text(
                  '${w.rank}${_ordinal(w.rank)} · #${w.entryNumber.toString().padLeft(4, '0')}'
                  '${w.userPhone?.trim().isNotEmpty == true ? ' · ${w.userPhone}' : ''}',
                  style: DrawRef.caption,
                ),
              ],
            ),
          ),
          Text(
            _statusLabel(w.claimStatus),
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: w.claimStatus == 'claimed'
                  ? Colors.green.shade700
                  : DrawRef.muted,
            ),
          ),
        ],
      ),
    );
  }

  String _ordinal(int n) {
    if (n == 1) return 'st';
    if (n == 2) return 'nd';
    if (n == 3) return 'rd';
    return 'th';
  }
}