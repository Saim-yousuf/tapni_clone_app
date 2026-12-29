import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tapni_app/models/chat_thread_summary.dart';
import 'package:tapni_app/providers/chat_provider.dart';
import 'package:tapni_app/screens/chat/chat_thread_screen.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/widgets/app_toast.dart';

Future<void> openChatWithUser(
  BuildContext context, {
  required String userId,
  String name = '',
  String username = '',
  String profilePhoto = '',
}) async {
  if (userId.isEmpty) return;
  final chat = context.read<ChatProvider>();
  final opened = await chat.openThreadWithUser(userId);
  if (!context.mounted) return;
  final threadId = opened.threadId;
  if (threadId == null || threadId.isEmpty) {
    showAppToast(
      context,
      opened.error ?? 'Could not open chat',
      kind: AppToastKind.error,
    );
    return;
  }
  ChatPeerSummary peer = ChatPeerSummary(
    id: userId,
    name: name,
    username: username,
    profilePhoto: profilePhoto,
  );
  for (final t in chat.threads) {
    if (t.id == threadId) {
      peer = t.peer;
      break;
    }
  }
  await Navigator.of(context).push(
    AppPageRoute(
      builder: (_) => ChatThreadScreen(threadId: threadId, peer: peer),
    ),
  );
}
