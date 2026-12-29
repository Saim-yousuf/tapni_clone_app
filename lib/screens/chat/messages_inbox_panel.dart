import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tapni_app/models/chat_thread_summary.dart';
import 'package:tapni_app/providers/chat_provider.dart';
import 'package:tapni_app/screens/chat/chat_thread_screen.dart';
import 'package:tapni_app/screens/find_user_screen.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/auth_ui.dart';
import 'package:tapni_app/widgets/chat_ui.dart';
import 'package:tapni_app/widgets/wa_chats_widgets.dart';

class MessagesInboxPanel extends StatefulWidget {
  const MessagesInboxPanel({super.key});

  @override
  State<MessagesInboxPanel> createState() => _MessagesInboxPanelState();
}

class _MessagesInboxPanelState extends State<MessagesInboxPanel> {
  Timer? _pollTimer;
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ChatProvider>().fetchThreads();
      _pollTimer = Timer.periodic(const Duration(seconds: 12), (_) {
        if (mounted) context.read<ChatProvider>().fetchThreads(silent: true);
      });
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _search.dispose();
    super.dispose();
  }

  String _formatTime(DateTime? at) {
    if (at == null) return '';
    final local = at.toLocal();
    final now = DateTime.now();
    if (local.year == now.year &&
        local.month == now.month &&
        local.day == now.day) {
      final h = local.hour > 12
          ? local.hour - 12
          : (local.hour == 0 ? 12 : local.hour);
      final m = local.minute.toString().padLeft(2, '0');
      final ap = local.hour >= 12 ? 'PM' : 'AM';
      return '$h:$m $ap';
    }
    final daysAgo = DateUtils.dateOnly(
      now,
    ).difference(DateUtils.dateOnly(local)).inDays;
    if (daysAgo == 1) return 'Yesterday';
    if (daysAgo < 7) {
      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return days[local.weekday - 1];
    }
    return '${local.day}/${local.month}/${local.year}';
  }

  String _preview(ChatThreadSummary t) {
    if (t.lastMessagePreview.isNotEmpty) return t.lastMessagePreview;
    switch (t.lastMessageType) {
      case 'image':
        return 'Photo';
      case 'video':
        return 'Video';
      case 'voice':
        return 'Voice message';
      case 'file':
        return 'File';
      case 'card':
        return 'Shared link';
      default:
        return '';
    }
  }

  IconData? _previewIcon(String type) => switch (type) {
    'image' => Icons.photo_camera_rounded,
    'video' => Icons.videocam_rounded,
    'voice' => Icons.mic_rounded,
    'file' => Icons.insert_drive_file_rounded,
    _ => null,
  };

  void _openThread(ChatThreadSummary thread) {
    Navigator.of(context)
        .push(
          AppPageRoute(
            builder: (_) =>
                ChatThreadScreen(threadId: thread.id, peer: thread.peer),
          ),
        )
        .then((_) {
          if (mounted) context.read<ChatProvider>().fetchThreads(silent: true);
        });
  }

  void _newChat() {
    Navigator.of(
      context,
    ).push(AppPageRoute(builder: (_) => const FindUserScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatProvider>();

    if (chat.loadingThreads && chat.threads.isEmpty) {
      return const Expanded(child: ContactsListShimmer());
    }

    if (chat.threadsError != null && chat.threads.isEmpty) {
      return Expanded(
        child: ChatEmptyState(
          icon: Icons.wifi_off_rounded,
          title: chat.threadsError!,
          action: AuthOutlinedPillButton(
            label: 'Retry',
            onPressed: () => chat.fetchThreads(),
          ),
        ),
      );
    }

    if (chat.threads.isEmpty) {
      return Expanded(
        child: ChatEmptyState(
          icon: Icons.chat_bubble_outline_rounded,
          title: 'No messages yet',
          subtitle:
              'Message friends and share menu items, draws, and reward cards.',
          action: AuthPrimaryPillButton(
            label: 'Start a chat',
            onPressed: _newChat,
          ),
        ),
      );
    }

    final query = _search.text.trim().toLowerCase();
    final threads = query.isEmpty
        ? chat.threads
        : chat.threads
              .where(
                (t) =>
                    t.peer.displayName.toLowerCase().contains(query) ||
                    t.peer.username.toLowerCase().contains(query),
              )
              .toList();

    return Expanded(
      child: Stack(
        children: [
          Column(
            children: [
              ChatSearchField(controller: _search, hint: 'Search chats'),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => chat.fetchThreads(silent: true),
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: threads.length,
                    itemBuilder: (context, index) {
                      final t = threads[index];
                      final unread = t.unreadCount > 0;
                      final icon = _previewIcon(t.lastMessageType);
                      return WaChatListTile(
                        showChevron: false,
                        previewIcon: icon == null
                            ? null
                            : Icon(
                                icon,
                                size: 16,
                                color: const Color(0xFF8E8E93),
                              ),
                        name: t.peer.displayName,
                        preview: _preview(t),
                        date: _formatTime(t.lastMessageAt),
                        highlightDate: unread,
                        unreadCount: unread ? t.unreadCount : null,
                        imageUrl: t.peer.profilePhoto.isNotEmpty
                            ? t.peer.profilePhoto
                            : null,
                        initial: t.peer.displayName.isNotEmpty
                            ? t.peer.displayName.characters.first
                            : '?',
                        onTap: () => _openThread(t),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            right: 20,
            bottom: 20,
            child: Material(
              color: WaUi.buttonDark,
              shape: const CircleBorder(),
              elevation: 6,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: _newChat,
                child: const SizedBox(
                  width: 56,
                  height: 56,
                  child: Icon(
                    Icons.add_comment_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
