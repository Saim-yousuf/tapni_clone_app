import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tapni_app/providers/chat_provider.dart';
import 'package:tapni_app/providers/profile_provider.dart';
import 'package:tapni_app/repository/draw_repo.dart';
import 'package:tapni_app/services/chat_share.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/chat_ui.dart';
import 'package:tapni_app/widgets/sheet_scaffold.dart';

class _DrawSharePick {
  final String drawId;
  final String title;
  final String subtitle;
  final Map<String, dynamic> snapshot;

  const _DrawSharePick({
    required this.drawId,
    required this.title,
    required this.subtitle,
    required this.snapshot,
  });
}

Future<void> showChatPickDrawSheet(
  BuildContext context, {
  String? threadId,
}) async {
  await showAppModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _ChatPickDrawSheet(threadId: threadId),
  );
}

class _ChatPickDrawSheet extends StatefulWidget {
  final String? threadId;

  const _ChatPickDrawSheet({this.threadId});

  @override
  State<_ChatPickDrawSheet> createState() => _ChatPickDrawSheetState();
}

class _ChatPickDrawSheetState extends State<_ChatPickDrawSheet> {
  final _repo = DrawRepo();
  bool _loading = true;
  List<_DrawSharePick> _owned = const [];
  List<_DrawSharePick> _joined = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final ownedFuture = _repo.fetchBusinessDraws();
    final joinedFuture = _repo.fetchMyDraws();
    final ownedDraws = await ownedFuture;
    final joinedRows = await joinedFuture;
    if (!mounted) return;

    final ownedPicks = <_DrawSharePick>[];
    for (final d in ownedDraws) {
      if (d.id.isEmpty) continue;
      if (d.status != 'active') continue;
      final biz = (d.businessName ?? '').trim();
      ownedPicks.add(
        _DrawSharePick(
          drawId: d.id,
          title: d.title,
          subtitle: biz.isNotEmpty ? '$biz · Your draw' : 'Your draw',
          snapshot: ChatShare.drawSnapshot(d),
        ),
      );
    }

    final ownedIds = ownedPicks.map((e) => e.drawId).toSet();
    final joinedPicks = <_DrawSharePick>[];
    for (final row in joinedRows) {
      if (row.drawId.isEmpty || ownedIds.contains(row.drawId)) continue;
      joinedPicks.add(
        _DrawSharePick(
          drawId: row.drawId,
          title: row.title,
          subtitle: row.businessName.isNotEmpty ? row.businessName : 'Draw',
          snapshot: ChatShare.drawRowSnapshot(row),
        ),
      );
    }

    setState(() {
      _owned = ownedPicks;
      _joined = joinedPicks;
      _loading = false;
    });
  }

  Future<void> _send(_DrawSharePick pick) async {
    final threadId = widget.threadId?.trim() ?? '';
    Navigator.of(context).pop();
    if (threadId.isNotEmpty) {
      final senderId = context.read<ProfileProvider>().profile.id ?? '';
      unawaited(
        context.read<ChatProvider>().sendCard(
          threadId: threadId,
          kind: 'draw',
          refId: pick.drawId,
          snapshot: pick.snapshot,
          senderId: senderId,
        ),
      );
      return;
    }
    unawaited(
      ChatShare.sendCard(
        context,
        kind: 'draw',
        refId: pick.drawId,
        snapshot: pick.snapshot,
      ),
    );
  }

  Widget _section(String label, List<_DrawSharePick> items) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
          child: Text(
            label,
            style: WaUi.caption.copyWith(
              fontWeight: FontWeight.w700,
              color: WaUi.secondaryText,
              letterSpacing: 0.2,
            ),
          ),
        ),
        ...items.map(
          (pick) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ChatRowTile(
              title: pick.title,
              subtitle: pick.subtitle,
              leading: const Icon(
                Icons.celebration_outlined,
                color: Colors.black,
              ),
              onTap: () => _send(pick),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final empty = !_loading && _owned.isEmpty && _joined.isEmpty;
    return ChatSheet(
      title: 'Share a draw',
      heightFactor: 0.75,
      child: _loading
          ? const ChatLoader()
          : empty
          ? const ChatEmptyState(
              icon: Icons.celebration_outlined,
              title: 'No draws to share',
              subtitle:
                  'Publish an active draw or join one, then share it here.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              children: [
                _section('Your draws', _owned),
                _section('Joined', _joined),
              ],
            ),
    );
  }
}
