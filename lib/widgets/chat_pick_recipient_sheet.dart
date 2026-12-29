import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tapni_app/models/chat_thread_summary.dart';
import 'package:tapni_app/providers/chat_provider.dart';
import 'package:tapni_app/screens/find_user_screen.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/wa_chats_widgets.dart';
import 'package:tapni_app/widgets/chat_ui.dart';
import 'package:tapni_app/widgets/sheet_scaffold.dart';

class ChatRecipientPick {
  final String threadId;
  final String recipientId;
  final ChatPeerSummary peer;

  const ChatRecipientPick({
    this.threadId = '',
    this.recipientId = '',
    required this.peer,
  });
}

Future<ChatRecipientPick?> showChatPickRecipientSheet(BuildContext context) {
  return showAppModalBottomSheet<ChatRecipientPick>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => const _ChatPickRecipientSheet(),
  );
}

class _ChatPickRecipientSheet extends StatelessWidget {
  const _ChatPickRecipientSheet();

  Future<void> _pickNew(BuildContext context) async {
    PublicUserResult? user;
    await Navigator.of(context).push(
      AppPageRoute(
        builder: (navCtx) => FindUserScreen(
          title: 'Send to',
          onUserSelected: (u) async {
            user = u;
            Navigator.of(navCtx).pop();
          },
        ),
      ),
    );
    if (user == null || !context.mounted) return;
    final u = user!;
    Navigator.of(context).pop(
      ChatRecipientPick(
        recipientId: u.id,
        peer: ChatPeerSummary(
          id: u.id,
          name: u.businessName.isNotEmpty ? u.businessName : u.name,
          username: u.username,
          profilePhoto: u.profilePhoto ?? '',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final threads = context.watch<ChatProvider>().threads;
    return ChatSheet(
      title: 'Send in chat',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: ChatRowTile(
              title: 'New message',
              leading: const Icon(
                Icons.person_add_outlined,
                color: Colors.black,
              ),
              onTap: () => _pickNew(context),
            ),
          ),
          Flexible(
            child: threads.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'No chats yet. Start a new message above.',
                      textAlign: TextAlign.center,
                      style: WaUi.caption,
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: threads.length,
                    itemBuilder: (context, index) {
                      final t = threads[index];
                      return WaChatListTile(
                        name: t.peer.displayName,
                        preview: t.lastMessagePreview,
                        date: '',
                        imageUrl: t.peer.profilePhoto.isNotEmpty
                            ? t.peer.profilePhoto
                            : null,
                        initial: t.peer.displayName.isNotEmpty
                            ? t.peer.displayName.characters.first
                            : '?',
                        showDivider: index < threads.length - 1,
                        onTap: () {
                          Navigator.of(context).pop(
                            ChatRecipientPick(
                              threadId: t.id,
                              recipientId: t.peer.id,
                              peer: t.peer,
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
