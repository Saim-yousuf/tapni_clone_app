import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/models/chat_message.dart';
import 'package:tapni_app/models/chat_thread_summary.dart';
import 'package:tapni_app/providers/chat_provider.dart';
import 'package:tapni_app/providers/profile_provider.dart';
import 'package:tapni_app/screens/chat/chat_info_screen.dart';
import 'package:tapni_app/screens/chat/chat_translate_settings_screen.dart';
import 'package:tapni_app/services/chat_card_navigation.dart';
import 'package:tapni_app/services/chat_media_service.dart';
import 'package:tapni_app/services/chat_share.dart';
import 'package:tapni_app/services/chat_voice_service.dart';
import 'package:tapni_app/services/translation_service.dart';
import 'package:tapni_app/services/voice_translate_service.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/widgets/auth_ui.dart';
import 'package:tapni_app/widgets/chat_attach_sheet.dart';
import 'package:tapni_app/widgets/chat_bubble.dart';
import 'package:tapni_app/widgets/chat_composer.dart';
import 'package:tapni_app/widgets/chat_media_viewer.dart';
import 'package:tapni_app/widgets/chat_message_actions.dart';
import 'package:tapni_app/widgets/chat_pick_catalog_sheet.dart';
import 'package:tapni_app/widgets/chat_pick_draw_sheet.dart';
import 'package:tapni_app/widgets/chat_pick_recipient_sheet.dart';
import 'package:tapni_app/widgets/chat_pick_reward_coupon_sheet.dart';
import 'package:tapni_app/widgets/microphone_permission_sheet.dart';
import 'package:tapni_app/widgets/chat_ui.dart';
import 'package:tapni_app/widgets/chat_wallpaper.dart';
import 'package:tapni_app/widgets/sheet_scaffold.dart';

class ChatThreadScreen extends StatefulWidget {
  final String threadId;
  final ChatPeerSummary peer;

  const ChatThreadScreen({
    super.key,
    required this.threadId,
    required this.peer,
  });

  static String? openThreadId;

  @override
  State<ChatThreadScreen> createState() => _ChatThreadScreenState();
}

class _ChatThreadScreenState extends State<ChatThreadScreen> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();
  bool _recordingVoice = false;
  bool _holdingVoice = false;
  ChatMessage? _replyTo;
  Timer? _pollTimer;
  int _pollTick = 0;
  final Map<String, GlobalKey> _rowKeys = {};
  bool _showJump = false;
  String? _seenLastId;
  String? _flashId;
  String? _heldId;
  final Map<String, String> _translations = {};
  final Set<String> _translating = {};
  final Map<String, VoiceTranslateResult> _voiceTranslations = {};
  final Set<String> _voiceTranslating = {};

  @override
  void initState() {
    super.initState();
    ChatThreadScreen.openThreadId = widget.threadId;
    _scroll.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ChatProvider>().fetchMessages(widget.threadId);
      _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
        if (!mounted) return;
        _pollTick++;
        final chat = context.read<ChatProvider>();
        if (_pollTick % 5 == 0) {
          await chat.fetchMessages(widget.threadId, silent: true);
        } else {
          await chat.pollNewMessages(widget.threadId);
        }
        if (_scroll.hasClients && _scroll.offset < 120) {
          _scrollToBottom();
        }
      });
    });
  }

  @override
  void dispose() {
    if (ChatThreadScreen.openThreadId == widget.threadId) {
      ChatThreadScreen.openThreadId = null;
    }
    _pollTimer?.cancel();
    unawaited(ChatVoiceService.cancelRecording());
    _text.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    final position = _scroll.position;
    if (position.pixels > position.maxScrollExtent - 600) {
      unawaited(context.read<ChatProvider>().loadOlder(widget.threadId));
    }
    final show = _scroll.offset > 300;
    if (show == _showJump) return;
    final messages = context.read<ChatProvider>().messagesFor(widget.threadId);
    setState(() {
      _showJump = show;
      _seenLastId = messages.isEmpty ? null : messages.last.id;
    });
  }

  Future<void> _jumpTo(String messageId) async {
    for (var i = 0; i < 200; i++) {
      final stable = context.read<ChatProvider>().stableId(messageId);
      final target = _rowKeys[stable]?.currentContext;
      if (target != null && target.mounted) {
        await Scrollable.ensureVisible(
          target,
          alignment: 0.4,
          duration: const Duration(milliseconds: 250),
        );
        if (!mounted) return;
        setState(() => _flashId = messageId);
        await Future<void>.delayed(const Duration(milliseconds: 900));
        if (mounted) setState(() => _flashId = null);
        return;
      }
      if (!mounted || !_scroll.hasClients) return;
      final position = _scroll.position;
      if (position.pixels >= position.maxScrollExtent) {
        final chat = context.read<ChatProvider>();
        if (!chat.hasOlderFor(widget.threadId)) return;
        await chat.loadOlder(widget.threadId);
        await WidgetsBinding.instance.endOfFrame;
        continue;
      }
      _scroll.jumpTo(
        (position.pixels + position.viewportDimension * 0.8).clamp(
          0,
          position.maxScrollExtent,
        ),
      );
      await WidgetsBinding.instance.endOfFrame;
    }
  }

  Widget _jumpButton(List<ChatMessage> messages) {
    final seen = messages.lastIndexWhere((m) => m.id == _seenLastId);
    final fresh = seen < 0 ? 0 : messages.length - 1 - seen;
    return Positioned(
      right: 12,
      bottom: 12,
      child: Badge(
        isLabelVisible: fresh > 0,
        label: Text('$fresh'),
        backgroundColor: Colors.black,
        child: Material(
          color: WaUi.surface,
          shape: const CircleBorder(),
          elevation: 3,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: _scrollToBottom,
            child: const SizedBox(
              width: 42,
              height: 42,
              child: Icon(Icons.keyboard_double_arrow_down_rounded),
            ),
          ),
        ),
      ),
    );
  }

  void _scrollToBottom() {
    if (!_scroll.hasClients) return;
    _scroll.animateTo(
      0,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _send() async {
    final body = _text.text.trim();
    if (body.isEmpty) return;
    final myId = context.read<ProfileProvider>().profile.id ?? '';
    final reply = _replyTo;
    final replyId = reply != null && !reply.id.startsWith('local_')
        ? reply.id
        : null;
    _text.clear();
    setState(() => _replyTo = null);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    await context.read<ChatProvider>().sendText(
      threadId: widget.threadId,
      text: body,
      senderId: myId,
      replyToId: replyId,
      replyPreview: reply != null
          ? ChatReplyTo(
              messageId: reply.id,
              senderId: reply.senderId,
              type: reply.type,
              preview: reply.previewLabel,
            )
          : null,
    );
  }

  void _onCardTap(ChatMessage message) {
    final card = message.card;
    if (card == null) return;
    openChatCard(context, card);
  }

  Future<void> _pickAndSendLocal({
    required String type,
    required Future<ChatPickedLocalMedia?> Function() pick,
  }) async {
    final picked = await pick();
    if (!mounted || picked == null) return;
    var caption = '';
    var durationSec = picked.durationSec;
    if (type == 'video' || type == 'file') {
      final size = await File(picked.path).length();
      if (!mounted) return;
      if (size > 7 * 1024 * 1024) {
        showAppToast(
          context,
          'File is too large. Maximum size is 7 MB.',
          kind: AppToastKind.error,
        );
        return;
      }
    }
    if (type == 'image' || type == 'video') {
      final typed = await showChatMediaPreview(
        context,
        path: picked.path,
        isVideo: type == 'video',
      );
      if (!mounted || typed == null) return;
      caption = typed.caption;
      durationSec = typed.durationSec ?? durationSec;
    }
    final myId = context.read<ProfileProvider>().profile.id ?? '';
    final reply = _replyTo;
    setState(() => _replyTo = null);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    await context.read<ChatProvider>().sendLocalMedia(
      threadId: widget.threadId,
      senderId: myId,
      type: type,
      localPath: picked.path,
      fileName: picked.fileName,
      mimeType: picked.mimeType,
      durationSec: durationSec,
      caption: caption,
      replyToId: reply != null && !reply.id.startsWith('local_')
          ? reply.id
          : null,
      replyPreview: reply != null
          ? ChatReplyTo(
              messageId: reply.id,
              senderId: reply.senderId,
              type: reply.type,
              preview: reply.previewLabel,
            )
          : null,
    );
  }

  Future<void> _onAttachKind(String kind) async {
    switch (kind) {
      case 'camera':
        await _pickAndSendLocal(
          type: 'image',
          pick: ChatMediaService.takePhoto,
        );
      case 'image':
        await _pickAndSendLocal(
          type: 'image',
          pick: ChatMediaService.pickPhoto,
        );
      case 'video':
        await _pickAndSendLocal(
          type: 'video',
          pick: ChatMediaService.pickVideo,
        );
      case 'file':
        await _pickAndSendLocal(
          type: 'file',
          pick: ChatMediaService.pickDocument,
        );
      case 'voice':
        await _pickAndSendLocal(
          type: 'voice',
          pick: ChatMediaService.pickVoiceFile,
        );
      case 'draw':
        await showChatPickDrawSheet(context, threadId: widget.threadId);
      case 'profile':
        await ChatShare.pickProfileAndSend(context);
      case 'menu_item':
      case 'product':
      case 'service':
      case 'portfolio':
        await showChatPickCatalogSheet(
          context,
          threadId: widget.threadId,
          cardKind: kind,
        );
      case 'coupon':
        await showChatPickCouponSheet(context, threadId: widget.threadId);
      case 'reward':
        await showChatPickRewardSheet(context, threadId: widget.threadId);
    }
  }

  Future<void> _openAttach() async {
    await showAppModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ChatAttachSheet(
        onPickKind: (kind) async {
          Navigator.of(ctx).pop();
          await _onAttachKind(kind);
        },
      ),
    );
  }

  Future<void> _onVoiceHoldStart() async {
    if (_recordingVoice) return;
    _holdingVoice = true;
    var ok = await ChatVoiceService.ensureMicPermission(openSettings: false);
    if (!ok && mounted) {
      ok = await showMicrophonePermissionSheet(context);
    }
    if (!ok) return;
    ok = await ChatVoiceService.startRecording();
    if (!mounted) return;
    if (!ok) {
      showAppToast(
        context,
        'Microphone permission is required',
        kind: AppToastKind.error,
      );
      return;
    }
    if (!_holdingVoice) {
      await ChatVoiceService.cancelRecording();
      return;
    }
    setState(() => _recordingVoice = true);
  }

  Future<void> _onVoiceHoldEnd() async {
    _holdingVoice = false;
    if (!_recordingVoice) return;
    setState(() => _recordingVoice = false);
    final recording = await ChatVoiceService.stopRecording();
    if (!mounted) return;
    if (recording == null) return;
    final myId = context.read<ProfileProvider>().profile.id ?? '';
    final reply = _replyTo;
    setState(() => _replyTo = null);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    await context.read<ChatProvider>().sendLocalMedia(
      threadId: widget.threadId,
      senderId: myId,
      type: 'voice',
      localPath: recording.path,
      fileName: 'voice.m4a',
      mimeType: 'audio/mp4',
      durationSec: recording.durationSec,
      replyToId: reply != null && !reply.id.startsWith('local_')
          ? reply.id
          : null,
      replyPreview: reply != null
          ? ChatReplyTo(
              messageId: reply.id,
              senderId: reply.senderId,
              type: reply.type,
              preview: reply.previewLabel,
            )
          : null,
    );
  }

  Future<void> _onVoiceHoldCancel() async {
    _holdingVoice = false;
    await ChatVoiceService.cancelRecording();
    if (mounted) setState(() => _recordingVoice = false);
  }

  Future<void> _react(ChatMessage msg, String emoji) async {
    final myId = context.read<ProfileProvider>().profile.id ?? '';
    final err = await context.read<ChatProvider>().react(
      threadId: widget.threadId,
      messageId: msg.id,
      emoji: emoji,
      userId: myId,
    );
    if (!mounted || err == null) return;
    showAppToast(context, err, kind: AppToastKind.error);
  }

  Future<void> _onReactionTap(ChatMessage msg) async {
    final myId = context.read<ProfileProvider>().profile.id ?? '';
    final remove = await showChatReactions(
      context,
      message: msg,
      myUserId: myId,
      peerName: widget.peer.name,
    );
    if (remove && mounted) await _react(msg, '');
  }

  /// Prompts the WhatsApp-style "Translate messages" setup (on/off + from/to
  /// languages) the first time translate is used, like WhatsApp does.
  /// Returns whether translate is enabled afterwards.
  Future<bool> _ensureTranslateEnabled() async {
    if (await TranslationService.isEnabled()) return true;
    if (!mounted) return false;
    await Navigator.of(
      context,
    ).push(AppPageRoute(builder: (_) => const ChatTranslateSettingsScreen()));
    return TranslationService.isEnabled();
  }

  Future<void> _toggleTranslate(ChatMessage msg) async {
    if (_translations.containsKey(msg.id)) {
      setState(() => _translations.remove(msg.id));
      return;
    }
    if (!await _ensureTranslateEnabled()) return;
    if (!mounted) return;
    setState(() => _translating.add(msg.id));
    final source = await TranslationService.sourceLanguage();
    final target = await TranslationService.targetLanguage();
    final result = await TranslationService.translate(
      msg.text,
      sourceCode: source,
      targetCode: target,
    );
    if (!mounted) return;
    setState(() {
      _translating.remove(msg.id);
      if (result != null) _translations[msg.id] = result;
    });
    if (result == null && mounted) {
      showAppToast(
        context,
        context.l10n.chatCouldNotTranslate,
        kind: AppToastKind.error,
      );
    }
  }

  Future<void> _onVoiceTranslate(ChatMessage msg) async {
    final media = msg.media;
    if (media == null) return;
    if (_voiceTranslations.containsKey(msg.id)) {
      setState(() => _voiceTranslations.remove(msg.id));
      return;
    }
    if (!await _ensureTranslateEnabled()) return;
    if (!mounted) return;
    setState(() => _voiceTranslating.add(msg.id));
    final source = await TranslationService.sourceLanguage();
    final target = await TranslationService.targetLanguage();
    final result = await VoiceTranslateService.transcribeAndTranslate(
      media,
      sourceCode: source,
      targetCode: target,
    );
    if (!mounted) return;
    setState(() => _voiceTranslating.remove(msg.id));
    if (result.failure != null) {
      showAppToast(
        context,
        _voiceFailureMessage(result.failure!),
        kind: AppToastKind.error,
      );
      return;
    }
    setState(() => _voiceTranslations[msg.id] = result);
  }

  String _voiceFailureMessage(VoiceTranslateFailure failure) {
    switch (failure) {
      case VoiceTranslateFailure.permissionDenied:
        return context.l10n.voiceTranslateMicDenied;
      case VoiceTranslateFailure.unsupported:
        return context.l10n.voiceTranslateUnsupported;
      case VoiceTranslateFailure.noSpeechHeard:
        return context.l10n.voiceTranslateNoSpeech;
    }
  }

  Future<void> _changeTranslateLanguage(ChatMessage msg) async {
    final current = await TranslationService.targetLanguage();
    if (!mounted) return;
    final code = await pickChatTranslateLanguage(context, selected: current);
    if (code == null || !mounted) return;
    await TranslationService.setTargetLanguage(code);
    if (!mounted) return;
    if (msg.type == 'voice') {
      setState(() => _voiceTranslations.remove(msg.id));
      await _onVoiceTranslate(msg);
    } else {
      setState(() => _translations.remove(msg.id));
      await _toggleTranslate(msg);
    }
  }

  Future<void> _onMessageAction(
    ChatMessage msg,
    BuildContext rowContext,
    bool outgoing,
    String peerId,
  ) async {
    if (MediaQuery.viewInsetsOf(context).bottom > 0) {
      _focus.unfocus();
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
    if (!mounted || !rowContext.mounted) return;
    final box = rowContext.findRenderObject() as RenderBox;
    final myId = context.read<ProfileProvider>().profile.id ?? '';
    final translateEnabled = await TranslationService.isEnabled();
    if (!mounted || !rowContext.mounted) return;
    setState(() => _heldId = msg.id);
    final action = await showChatMessageActions(
      context,
      message: msg,
      isOutgoing: outgoing,
      anchor: box.localToGlobal(Offset.zero) & box.size,
      preview: ChatBubble(
        message: msg,
        isOutgoing: outgoing,
        peerUserId: peerId,
        peerName: widget.peer.displayName,
      ),
      selected: myReaction(msg, myId),
      translateEnabled: translateEnabled,
    );
    if (mounted) setState(() => _heldId = null);
    if (!mounted || action == null) return;
    if (action == 'reply') {
      setState(() => _replyTo = msg);
      _focus.requestFocus();
      return;
    }
    if (action == 'copy') {
      showAppToast(context, 'Copied', kind: AppToastKind.success);
      return;
    }
    if (action.startsWith('react:')) {
      await _react(msg, action.substring(6));
      return;
    }
    if (action == 'translate') {
      if (msg.type == 'voice') {
        await _onVoiceTranslate(msg);
      } else {
        await _toggleTranslate(msg);
      }
      return;
    }
    if (action == 'forward') {
      final pick = await showChatPickRecipientSheet(context);
      if (pick == null || !mounted) return;
      var targetId = pick.threadId;
      if (targetId.isEmpty && pick.recipientId.isNotEmpty) {
        final opened = await context.read<ChatProvider>().openThreadWithUser(
          pick.recipientId,
        );
        if (!mounted) return;
        targetId = opened.threadId ?? '';
      }
      if (targetId.isEmpty) {
        if (!mounted) return;
        showAppToast(context, 'Could not forward', kind: AppToastKind.error);
        return;
      }
      final myId = context.read<ProfileProvider>().profile.id ?? '';
      final err = await context.read<ChatProvider>().forwardMessage(
        targetThreadId: targetId,
        message: msg,
        senderId: myId,
      );
      if (!mounted) return;
      if (err != null) {
        showAppToast(context, err, kind: AppToastKind.error);
      } else {
        showAppToast(context, 'Forwarded', kind: AppToastKind.success);
      }
    }
  }

  void _openInfo() {
    Navigator.of(context).push(
      AppPageRoute(
        builder: (_) =>
            ChatInfoScreen(threadId: widget.threadId, peer: widget.peer),
      ),
    );
  }

  Widget _dayChip(DateTime day) {
    final today = DateUtils.dateOnly(DateTime.now());
    final diff = today.difference(DateUtils.dateOnly(day)).inDays;
    final label = diff == 0
        ? 'Today'
        : diff == 1
        ? 'Yesterday'
        : MaterialLocalizations.of(context).formatMediumDate(day);
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: ChatWallpaper.bubbleFill,
          borderRadius: BorderRadius.circular(WaUi.radiusPill),
        ),
        child: Text(label, style: WaUi.label),
      ),
    );
  }

  Widget _messageRow(
    ChatMessage msg,
    bool outgoing,
    String peerId,
    bool firstOfGroup,
  ) {
    final stable = context.read<ChatProvider>().stableId(msg.id);
    final rowKey = _rowKeys.putIfAbsent(stable, GlobalKey.new);
    return AnimatedContainer(
      key: rowKey,
      duration: const Duration(milliseconds: 250),
      color: _flashId == msg.id ? Colors.black12 : Colors.transparent,
      padding: EdgeInsets.only(top: firstOfGroup ? 8 : 2),
      child: Dismissible(
        key: ValueKey('swipe_$stable'),
        direction: DismissDirection.startToEnd,
        dismissThresholds: const {DismissDirection.startToEnd: 0.2},
        confirmDismiss: (_) async {
          HapticFeedback.lightImpact();
          setState(() => _replyTo = msg);
          _focus.requestFocus();
          return false;
        },
        background: const Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: Colors.white,
              child: Icon(Icons.reply_rounded, size: 18, color: Colors.black),
            ),
          ),
        ),
        child: Visibility(
          visible: _heldId != msg.id,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: Builder(
            builder: (rowContext) => ChatBubble(
              message: msg,
              stableId: stable,
              isOutgoing: outgoing,
              peerUserId: peerId,
              peerName: widget.peer.displayName,
              firstOfGroup: firstOfGroup,
              onReplyTap: () => _jumpTo(msg.replyTo?.messageId ?? ''),
              onCardTap: () => _onCardTap(msg),
              translatedText: _translations[msg.id],
              translating: _translating.contains(msg.id),
              voiceTranslating: _voiceTranslating.contains(msg.id),
              voiceTranslation: _voiceTranslations[msg.id],
              onChangeTranslateLanguage: () => _changeTranslateLanguage(msg),
              onLongPress: () =>
                  _onMessageAction(msg, rowContext, outgoing, peerId),
              onReactionTap: () => _onReactionTap(msg),
              onRetry: outgoing && msg.delivery == ChatMessageDelivery.failed
                  ? () => context.read<ChatProvider>().retryLocalMessage(
                      threadId: widget.threadId,
                      localId: msg.id,
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final myId = context.watch<ProfileProvider>().profile.id ?? '';
    final chat = context.watch<ChatProvider>();
    final messages = chat.messagesFor(widget.threadId);
    final loading = chat.loadingMessagesFor(widget.threadId);
    final error = chat.messageErrorFor(widget.threadId);
    final peerId = widget.peer.id;

    return Scaffold(
      backgroundColor: WaUi.surface,
      appBar: ChatAppBar(
        centerTitle: false,
        title: InkWell(
          onTap: _openInfo,
          borderRadius: BorderRadius.circular(WaUi.radiusMd),
          child: Row(
            children: [
              ChatAvatar(photoUrl: widget.peer.profilePhoto),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.peer.displayName,
                      style: WaUi.toolsTitleOf(
                        size: 17,
                        weight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (widget.peer.username.isNotEmpty)
                      Text(
                        '@${widget.peer.username}',
                        style: WaUi.caption.copyWith(fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.more_vert), onPressed: _openInfo),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ChatWallpaper(
              child: loading && messages.isEmpty
                  ? const ChatLoader()
                  : error != null && messages.isEmpty
                  ? ChatEmptyState(
                      icon: Icons.wifi_off_rounded,
                      title: error,
                      action: AuthOutlinedPillButton(
                        label: 'Retry',
                        onPressed: () => context
                            .read<ChatProvider>()
                            .fetchMessages(widget.threadId),
                      ),
                    )
                  : messages.isEmpty
                  ? const ChatEmptyState(
                      icon: Icons.waving_hand_outlined,
                      title: 'Say hello',
                      subtitle: 'Send the first message.',
                    )
                  : Stack(
                      children: [
                        ListView.builder(
                          controller: _scroll,
                          reverse: true,
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                          itemCount:
                              messages.length +
                              (chat.loadingOlderFor(widget.threadId) ? 1 : 0),
                          findChildIndexCallback: (key) {
                            final id = (key as ValueKey<String>).value;
                            if (id == 'older-loader') return null;
                            final at = messages.indexWhere(
                              (m) => chat.stableId(m.id) == id,
                            );
                            return at < 0 ? null : messages.length - 1 - at;
                          },
                          itemBuilder: (context, index) {
                            if (index >= messages.length) {
                              return const Padding(
                                key: ValueKey('older-loader'),
                                padding: EdgeInsets.all(12),
                                child: ChatLoader(),
                              );
                            }
                            final at = messages.length - 1 - index;
                            final msg = messages[at];
                            final day = msg.createdAt?.toLocal();
                            final previous = at > 0
                                ? messages[at - 1].createdAt?.toLocal()
                                : null;
                            final showDay =
                                day != null &&
                                (previous == null ||
                                    !DateUtils.isSameDay(day, previous));
                            final outgoing = msg.senderId == myId;
                            return Column(
                              key: ValueKey(chat.stableId(msg.id)),
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (showDay) _dayChip(day),
                                _messageRow(
                                  msg,
                                  outgoing,
                                  peerId,
                                  showDay ||
                                      at == 0 ||
                                      messages[at - 1].senderId != msg.senderId,
                                ),
                              ],
                            );
                          },
                        ),
                        if (_showJump) _jumpButton(messages),
                      ],
                    ),
            ),
          ),
          ChatComposer(
            controller: _text,
            focusNode: _focus,
            onSend: _send,
            onAttach: _openAttach,
            onCamera: () => _onAttachKind('camera'),
            onVoiceHoldStart: _onVoiceHoldStart,
            onVoiceHoldEnd: _onVoiceHoldEnd,
            onVoiceHoldCancel: _onVoiceHoldCancel,
            recordingVoice: _recordingVoice,
            replyTo: _replyTo,
            replyName: _replyTo?.senderId == myId
                ? 'You'
                : widget.peer.displayName,
            onClearReply: () => setState(() => _replyTo = null),
          ),
        ],
      ),
    );
  }
}
