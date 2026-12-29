import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:tapni_app/models/chat_message.dart';
import 'package:tapni_app/models/chat_thread_summary.dart';
import 'package:tapni_app/providers/connectivity_provider.dart';
import 'package:tapni_app/repository/chat_repo.dart';
import 'package:tapni_app/services/chat_media_cache.dart';
import 'package:tapni_app/services/chat_media_service.dart';
import 'package:tapni_app/services/chat_outbox_store.dart';
import 'package:tapni_app/services/chat_upload_progress.dart';
import 'package:tapni_app/services/account_storage.dart';
import 'package:tapni_app/utils/api_handler.dart';

class ChatProvider extends ChangeNotifier {
  ChatProvider() {
    unawaited(ensureOutboxLoaded());
  }

  final ChatRepo _repo = ChatRepo();

  List<ChatThreadSummary> _threads = [];
  bool _loadingThreads = false;
  String? _threadsError;

  final Map<String, List<ChatMessage>> _messagesByThread = {};
  final Map<String, bool> _loadingMessages = {};
  final Map<String, String?> _messageErrors = {};

  List<ChatOutboxEntry> _outbox = [];
  bool _outboxReady = false;
  bool _flushingOutbox = false;

  static const int _pageSize = 30;
  final Set<String> _hasOlder = {};
  final Set<String> _loadingOlder = {};
  final Set<String> _polling = {};
  final Map<String, String> _stableIds = {};
  int _session = 0;

  bool hasOlderFor(String threadId) => _hasOlder.contains(threadId);

  bool loadingOlderFor(String threadId) => _loadingOlder.contains(threadId);

  String stableId(String messageId) => _stableIds[messageId] ?? messageId;

  void reset() {
    _session++;
    _threads = [];
    _loadingThreads = false;
    _threadsError = null;
    _messagesByThread.clear();
    _loadingMessages.clear();
    _messageErrors.clear();
    _hasOlder.clear();
    _loadingOlder.clear();
    _polling.clear();
    _stableIds.clear();
    _outboxReady = false;
    _outbox = [];
    notifyListeners();
    unawaited(ensureOutboxLoaded());
  }

  ChatMessage _keepLocalFile(ChatMessage server, ChatMessage? local) {
    final path = local?.media?.localPath ?? '';
    final media = server.media;
    if (path.isEmpty || media == null || media.localPath.isNotEmpty) {
      return server;
    }
    return server.copyWith(
      media: ChatMediaPayload(
        url: media.url,
        mimeType: media.mimeType,
        fileName: media.fileName,
        durationSec: media.durationSec ?? local?.media?.durationSec,
        localPath: path,
      ),
    );
  }

  List<ChatThreadSummary> get threads => _threads;
  bool get loadingThreads => _loadingThreads;
  String? get threadsError => _threadsError;

  int get totalUnread => _threads.fold(0, (sum, t) => sum + t.unreadCount);

  List<ChatMessage> messagesFor(String threadId) =>
      _messagesByThread[threadId] ?? const [];

  bool loadingMessagesFor(String threadId) =>
      _loadingMessages[threadId] ?? false;

  String? messageErrorFor(String threadId) => _messageErrors[threadId];

  Future<void> ensureOutboxLoaded() async {
    if (_outboxReady) return;
    _outbox = await ChatOutboxStore.load();
    _outboxReady = true;
    _hydrateOutboxMessages();
    notifyListeners();
    unawaited(flushOutbox());
  }

  void _hydrateOutboxMessages() {
    final active = AccountStorage.getActiveAccount()?.userId ?? '';
    for (final entry in _outbox) {
      if (active.isNotEmpty && active != 'legacy' && entry.senderId != active) {
        continue;
      }
      final existing = messagesFor(entry.threadId);
      if (existing.any((m) => m.id == entry.localId)) continue;
      _appendMessage(entry.threadId, _messageFromOutbox(entry));
    }
  }

  ChatMessage _messageFromOutbox(ChatOutboxEntry entry) {
    final created = DateTime.tryParse(entry.createdAtIso) ?? DateTime.now();
    return ChatMessage(
      id: entry.localId,
      threadId: entry.threadId,
      senderId: entry.senderId,
      type: entry.type,
      text: entry.text,
      card: entry.card != null ? ChatCardPayload.fromJson(entry.card) : null,
      media: entry.media != null
          ? ChatMediaPayload.fromJson(entry.media)
          : null,
      replyTo: null,
      createdAt: created,
      readBy: [entry.senderId],
      delivery: ChatMessageDelivery.pending,
    );
  }

  static List<ChatMessage> withoutEchoes(
    List<ChatMessage> current,
    List<ChatMessage> incoming,
  ) {
    final sending = current
        .where((m) => m.isLocal && m.delivery == ChatMessageDelivery.sending)
        .toList();
    if (sending.isEmpty) return incoming;
    final known = {for (final m in current) m.id};
    return incoming.where((server) {
      if (known.contains(server.id)) return true;
      final at = sending.indexWhere(
        (local) =>
            local.senderId == server.senderId &&
            local.type == server.type &&
            local.text.trim() == server.text.trim() &&
            !(server.createdAt?.isBefore(
                  local.createdAt!.subtract(const Duration(minutes: 5)),
                ) ??
                false),
      );
      if (at < 0) return true;
      sending.removeAt(at);
      return false;
    }).toList();
  }

  List<ChatMessage> _mergeWithLocalPending(
    String threadId,
    List<ChatMessage> serverMessages,
  ) {
    final locals = (messagesFor(
      threadId,
    )).where((m) => m.isLocal && m.isAwaitingSend).toList();
    if (locals.isEmpty) return serverMessages;
    final map = <String, ChatMessage>{for (final m in serverMessages) m.id: m};
    for (final m in locals) {
      map.putIfAbsent(m.id, () => m);
    }
    final merged = map.values.toList()
      ..sort(
        (a, b) => (a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0))
            .compareTo(b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0)),
      );
    return merged;
  }

  void _upsertMessages(String threadId, List<ChatMessage> incoming) {
    if (incoming.isEmpty) return;
    final map = <String, ChatMessage>{
      for (final m in (messagesFor(threadId))) m.id: m,
    };
    for (final m in incoming) {
      map[m.id] = _keepLocalFile(m, map[m.id]);
    }
    final merged = map.values.toList()
      ..sort(
        (a, b) => (a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0))
            .compareTo(b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0)),
      );
    _messagesByThread[threadId] = merged;
    notifyListeners();
  }

  void _appendMessage(String threadId, ChatMessage msg) {
    _upsertMessages(threadId, [msg]);
  }

  void _replaceLocalMessage(
    String threadId,
    String localId,
    ChatMessage serverMessage,
  ) {
    final list = [...messagesFor(threadId)]
      ..removeWhere((m) => m.id == serverMessage.id);
    _stableIds[serverMessage.id] = localId;
    final i = list.indexWhere((m) => m.id == localId);
    if (i >= 0) {
      list[i] = _keepLocalFile(serverMessage, list[i]);
    } else {
      list.add(serverMessage);
    }
    list.sort(
      (a, b) => (a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0))
          .compareTo(b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0)),
    );
    _messagesByThread[threadId] = list;
    notifyListeners();
  }

  void _setLocalDelivery(
    String threadId,
    String localId,
    ChatMessageDelivery delivery,
  ) {
    final list = messagesFor(threadId);
    final i = list.indexWhere((m) => m.id == localId);
    if (i < 0) return;
    final updated = [...list];
    updated[i] = updated[i].copyWith(delivery: delivery);
    _messagesByThread[threadId] = updated;
    notifyListeners();
  }

  void _removeLocalMessage(String threadId, String localId) {
    final list = messagesFor(threadId).where((m) => m.id != localId).toList();
    _messagesByThread[threadId] = list;
    notifyListeners();
  }

  bool _shouldQueueSend(ApiResponse<dynamic> res) {
    if (res.statusCode == 0) return true;
    if (ConnectivityProvider.instance?.isOffline == true) return true;
    final msg = (res.message ?? '').toLowerCase();
    if (msg.contains('socket') ||
        msg.contains('network') ||
        msg.contains('internet') ||
        msg.contains('connection') ||
        msg.contains('timed out') ||
        msg.contains('timeout')) {
      return true;
    }
    return false;
  }

  Future<void> _persistOutbox() async {
    await ChatOutboxStore.save(_outbox);
  }

  Future<void> _enqueueOutbox(ChatOutboxEntry entry) async {
    await ensureOutboxLoaded();
    final i = _outbox.indexWhere((e) => e.localId == entry.localId);
    if (i >= 0) {
      _outbox[i] = entry;
    } else {
      _outbox.add(entry);
    }
    await _persistOutbox();
  }

  Future<void> _dequeueOutbox(String localId) async {
    await ensureOutboxLoaded();
    _outbox = _outbox.where((e) => e.localId != localId).toList();
    await _persistOutbox();
  }

  String _newLocalId() => 'local_${DateTime.now().microsecondsSinceEpoch}';

  Map<String, dynamic>? _apiMediaMap(Map<String, dynamic>? media) {
    if (media == null) return null;
    final copy = Map<String, dynamic>.from(media);
    copy.remove('localPath');
    return copy;
  }

  void _patchLocalMessageMedia(
    String threadId,
    String localId,
    Map<String, dynamic> media,
  ) {
    final list = messagesFor(threadId);
    final i = list.indexWhere((m) => m.id == localId);
    if (i < 0) return;
    final updated = [...list];
    final old = updated[i];
    updated[i] = ChatMessage(
      id: old.id,
      threadId: old.threadId,
      senderId: old.senderId,
      type: old.type,
      text: old.text,
      card: old.card,
      media: ChatMediaPayload.fromJson(media),
      replyTo: old.replyTo,
      reactions: old.reactions,
      createdAt: old.createdAt,
      readBy: old.readBy,
      delivery: old.delivery,
    );
    _messagesByThread[threadId] = updated;
    notifyListeners();
  }

  Future<Map<String, dynamic>> _storeMediaForQueue(
    Map<String, dynamic> media,
    String localId,
  ) async {
    final m = Map<String, dynamic>.from(media);
    final path = m['localPath']?.toString() ?? '';
    if (path.isNotEmpty) {
      final stored = await ChatMediaCache.persistForOutbox(
        sourcePath: path,
        localId: localId,
      );
      if (stored != null && stored.isNotEmpty) {
        m['localPath'] = stored;
      }
    }
    return m;
  }

  Future<Map<String, dynamic>?> _resolveOutgoingMedia({
    required String type,
    required Map<String, dynamic>? media,
    required String threadId,
    required String localId,
  }) async {
    if (media == null) return null;
    if (!['image', 'video', 'file', 'voice'].contains(type)) {
      return _apiMediaMap(media);
    }
    final m = Map<String, dynamic>.from(media);
    if ((m['url']?.toString() ?? '').isNotEmpty) {
      return _apiMediaMap(m);
    }
    final localPath = m['localPath']?.toString() ?? '';
    if (localPath.isEmpty) return null;
    if (ConnectivityProvider.instance?.isOffline == true) return null;

    final uploaded = await ChatMediaService.uploadFromPath(
      path: localPath,
      fileName: m['fileName']?.toString() ?? '',
      mimeType: m['mimeType']?.toString() ?? '',
      compressAsImage: type == 'image',
      onProgress: (p) => ChatUploadProgress.of(localId).value = p,
    );
    if (uploaded == null) return null;
    m['url'] = uploaded.url;
    m['fileName'] = uploaded.fileName;
    m['mimeType'] = uploaded.mimeType;
    _patchLocalMessageMedia(threadId, localId, m);
    return _apiMediaMap(m);
  }

  String _outgoingPreview({
    required String type,
    String text = '',
    ChatCardPayload? card,
    ChatMediaPayload? media,
  }) {
    final trimmed = text.trim();
    if (trimmed.isNotEmpty) return trimmed;
    if (type == 'card' && card != null) return card.title;
    switch (type) {
      case 'image':
        return 'Photo';
      case 'video':
        return 'Video';
      case 'voice':
        return 'Voice message';
      case 'file':
        final name = media?.fileName ?? '';
        return name.isNotEmpty ? name : 'File';
      case 'card':
        return 'Shared link';
      default:
        return 'Message';
    }
  }

  void _touchThreadAfterOutgoing(
    String threadId, {
    required String type,
    required String preview,
  }) {
    final now = DateTime.now();
    final i = _threads.indexWhere((t) => t.id == threadId);
    if (i < 0) return;
    final t = _threads[i];
    final updated = ChatThreadSummary(
      id: t.id,
      peer: t.peer,
      lastMessagePreview: preview,
      lastMessageType: type,
      lastMessageAt: now,
      unreadCount: t.unreadCount,
    );
    _threads = [updated, ..._threads.sublist(0, i), ..._threads.sublist(i + 1)];
    notifyListeners();
  }

  Future<void> _dispatchSend({
    required String threadId,
    required String senderId,
    required String type,
    String text = '',
    Map<String, dynamic>? card,
    Map<String, dynamic>? media,
    String? replyToId,
    ChatReplyTo? replyPreview,
    required String localId,
    required bool createdOptimistic,
  }) async {
    await ensureOutboxLoaded();

    ChatUploadProgress.clear(localId);
    if (createdOptimistic || media != null) {
      _setLocalDelivery(threadId, localId, ChatMessageDelivery.sending);
    }

    var outboundMedia = media;
    if (['image', 'video', 'file', 'voice'].contains(type)) {
      final resolved = await _resolveOutgoingMedia(
        type: type,
        media: media,
        threadId: threadId,
        localId: localId,
      );
      if (resolved == null) {
        final needsUpload =
            media != null &&
            (media['url']?.toString().isEmpty ?? true) &&
            (media['localPath']?.toString().isNotEmpty ?? false);
        if (needsUpload && !ChatMediaService.lastUploadRejected) {
          final stored = await _storeMediaForQueue(media, localId);
          await _enqueueOutbox(
            ChatOutboxEntry(
              localId: localId,
              threadId: threadId,
              senderId: senderId,
              type: type,
              text: text,
              media: stored,
              replyToId: replyToId,
              createdAtIso: DateTime.now().toUtc().toIso8601String(),
            ),
          );
          _setLocalDelivery(threadId, localId, ChatMessageDelivery.pending);
          return;
        }
        _setLocalDelivery(threadId, localId, ChatMessageDelivery.failed);
        return;
      }
      outboundMedia = resolved;
    }

    final offline = ConnectivityProvider.instance?.isOffline == true;
    if (offline) {
      Map<String, dynamic>? storedMedia = media;
      if (media != null &&
          (media['localPath']?.toString().isNotEmpty ?? false)) {
        storedMedia = await _storeMediaForQueue(media, localId);
      }
      await _enqueueOutbox(
        ChatOutboxEntry(
          localId: localId,
          threadId: threadId,
          senderId: senderId,
          type: type,
          text: text,
          card: card,
          media: storedMedia,
          replyToId: replyToId,
          createdAtIso: DateTime.now().toUtc().toIso8601String(),
        ),
      );
      _setLocalDelivery(threadId, localId, ChatMessageDelivery.pending);
      return;
    }

    final res = await _repo.sendMessage(
      threadId: threadId,
      type: type,
      text: text,
      card: card,
      media: outboundMedia,
      replyToId: replyToId,
    );

    if (res.success) {
      final data = res.data;
      if (data is Map && data['message'] is Map) {
        final msg = ChatMessage.fromJson(
          Map<String, dynamic>.from(data['message'] as Map),
        );
        await _dequeueOutbox(localId);
        _replaceLocalMessage(threadId, localId, msg);
        await fetchThreads(silent: true);
        return;
      }
    }

    if (_shouldQueueSend(res)) {
      Map<String, dynamic>? storedMedia = media;
      if (media != null &&
          (media['localPath']?.toString().isNotEmpty ?? false)) {
        storedMedia = await _storeMediaForQueue(media, localId);
      }
      await _enqueueOutbox(
        ChatOutboxEntry(
          localId: localId,
          threadId: threadId,
          senderId: senderId,
          type: type,
          text: text,
          card: card,
          media: storedMedia ?? outboundMedia,
          replyToId: replyToId,
          createdAtIso: DateTime.now().toUtc().toIso8601String(),
        ),
      );
      _setLocalDelivery(threadId, localId, ChatMessageDelivery.pending);
      return;
    }

    _setLocalDelivery(threadId, localId, ChatMessageDelivery.failed);
  }

  Future<void> flushOutbox() async {
    await ensureOutboxLoaded();
    if (_flushingOutbox || _outbox.isEmpty) return;
    if (ConnectivityProvider.instance?.isOffline == true) return;

    _flushingOutbox = true;
    try {
      final active = AccountStorage.getActiveAccount()?.userId ?? '';
      final pending = _outbox
          .where(
            (e) => active.isEmpty || active == 'legacy' || e.senderId == active,
          )
          .toList();
      for (final entry in pending) {
        if (!_outbox.any((e) => e.localId == entry.localId)) continue;
        final threadId = entry.threadId;
        if (!messagesFor(threadId).any((m) => m.id == entry.localId)) {
          _appendMessage(threadId, _messageFromOutbox(entry));
        }
        await _dispatchSend(
          threadId: threadId,
          senderId: entry.senderId,
          type: entry.type,
          text: entry.text,
          card: entry.card,
          media: entry.media,
          replyToId: entry.replyToId,
          localId: entry.localId,
          createdOptimistic: false,
        );
      }
    } finally {
      _flushingOutbox = false;
    }
  }

  Future<void> fetchThreads({bool silent = false}) async {
    if (!silent) {
      _loadingThreads = true;
      _threadsError = null;
      notifyListeners();
    }
    final session = _session;
    final res = await _repo.listThreads();
    if (session != _session) return;
    if (!res.success) {
      _threadsError = res.message ?? 'Could not load messages';
      _loadingThreads = false;
      notifyListeners();
      return;
    }
    final data = res.data;
    final list = data is Map ? data['threads'] : null;
    if (list is List) {
      _threads = list
          .whereType<Map>()
          .map((e) => ChatThreadSummary.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    _loadingThreads = false;
    _threadsError = null;
    notifyListeners();
  }

  Future<({String? threadId, String? error})> openThreadWithUser(
    String recipientId,
  ) async {
    final res = await _repo.openThread(recipientId: recipientId);
    if (!res.success) {
      return (threadId: null, error: res.message ?? 'Could not open chat');
    }
    final data = res.data;
    if (data is! Map) {
      return (threadId: null, error: 'Invalid response');
    }
    final thread = data['thread'];
    if (thread is! Map) {
      return (threadId: null, error: 'Invalid thread');
    }
    final id = thread['id']?.toString() ?? '';
    if (id.isEmpty) {
      return (threadId: null, error: 'Invalid thread');
    }
    await fetchThreads(silent: true);
    return (threadId: id, error: null);
  }

  Future<void> fetchMessages(String threadId, {bool silent = false}) async {
    if (!silent) {
      _loadingMessages[threadId] = true;
      _messageErrors[threadId] = null;
      notifyListeners();
    }
    final session = _session;
    final res = await _repo.listMessages(threadId: threadId, limit: _pageSize);
    if (session != _session) return;
    if (!res.success) {
      _messageErrors[threadId] = res.message ?? 'Could not load chat';
      _loadingMessages[threadId] = false;
      notifyListeners();
      return;
    }
    final parsed = _parseMessages(res.data);
    if (parsed != null) {
      final msgs = withoutEchoes(messagesFor(threadId), parsed);
      final known = {for (final m in messagesFor(threadId)) m.id: m};
      final ids = {for (final m in msgs) m.id};
      final joined = silent && ids.any(known.containsKey);
      final fresh = [for (final m in msgs) _keepLocalFile(m, known[m.id])];
      if (joined) {
        final oldest = msgs.first.createdAt;
        final older = messagesFor(threadId).where(
          (m) =>
              !m.isLocal &&
              !ids.contains(m.id) &&
              oldest != null &&
              (m.createdAt?.isBefore(oldest) ?? false),
        );
        _messagesByThread[threadId] = _mergeWithLocalPending(threadId, [
          ...older,
          ...fresh,
        ]);
      } else {
        _messagesByThread[threadId] = _mergeWithLocalPending(threadId, fresh);
        if (parsed.length >= _pageSize) {
          _hasOlder.add(threadId);
        } else {
          _hasOlder.remove(threadId);
        }
      }
    }
    _loadingMessages[threadId] = false;
    _messageErrors[threadId] = null;
    notifyListeners();
    unawaited(_repo.markRead(threadId: threadId));
    _clearUnreadLocal(threadId);
  }

  List<ChatMessage>? _parseMessages(dynamic data) {
    final list = data is Map ? data['messages'] : null;
    if (list is! List) return null;
    return list
        .whereType<Map>()
        .map((e) => ChatMessage.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> loadOlder(String threadId) async {
    if (!_hasOlder.contains(threadId) || _loadingOlder.contains(threadId)) {
      return;
    }
    String? firstId;
    for (final m in messagesFor(threadId)) {
      if (!m.isLocal) {
        firstId = m.id;
        break;
      }
    }
    if (firstId == null) return;
    _loadingOlder.add(threadId);
    notifyListeners();
    final session = _session;
    final res = await _repo.listMessages(
      threadId: threadId,
      before: firstId,
      limit: _pageSize,
    );
    if (session != _session) return;
    _loadingOlder.remove(threadId);
    final older = res.success ? _parseMessages(res.data) : null;
    if (older != null) {
      if (older.length < _pageSize) _hasOlder.remove(threadId);
      _upsertMessages(threadId, older);
    }
    notifyListeners();
  }

  String? _lastServerMessageId(String threadId) {
    final list = messagesFor(threadId);
    for (var i = list.length - 1; i >= 0; i--) {
      if (!list[i].isLocal) return list[i].id;
    }
    return null;
  }

  Future<void> pollNewMessages(String threadId) async {
    if (!_polling.add(threadId)) return;
    try {
      await _pollNewMessages(threadId);
    } finally {
      _polling.remove(threadId);
    }
  }

  Future<void> _pollNewMessages(String threadId) async {
    final lastId = _lastServerMessageId(threadId);
    if (lastId == null || lastId.isEmpty) return;
    final session = _session;
    final res = await _repo.listMessages(
      threadId: threadId,
      after: lastId,
      limit: 40,
    );
    if (session != _session || !res.success) return;
    final data = res.data;
    final list = data is Map ? data['messages'] : null;
    if (list is! List || list.isEmpty) return;
    final incoming = list
        .whereType<Map>()
        .map((e) => ChatMessage.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    _upsertMessages(threadId, withoutEchoes(messagesFor(threadId), incoming));
    unawaited(_repo.markRead(threadId: threadId));
    _clearUnreadLocal(threadId);
    await fetchThreads(silent: true);
  }

  void _clearUnreadLocal(String threadId) {
    final i = _threads.indexWhere((t) => t.id == threadId);
    if (i < 0) return;
    final t = _threads[i];
    if (t.unreadCount == 0) return;
    _threads = [
      ..._threads.sublist(0, i),
      ChatThreadSummary(
        id: t.id,
        peer: t.peer,
        lastMessagePreview: t.lastMessagePreview,
        lastMessageType: t.lastMessageType,
        lastMessageAt: t.lastMessageAt,
        unreadCount: 0,
      ),
      ..._threads.sublist(i + 1),
    ];
    notifyListeners();
  }

  void _optimisticOutgoing({
    required String threadId,
    required String localId,
    required String senderId,
    required String type,
    String text = '',
    ChatCardPayload? card,
    ChatMediaPayload? media,
    ChatReplyTo? replyTo,
  }) {
    _appendMessage(
      threadId,
      ChatMessage(
        id: localId,
        threadId: threadId,
        senderId: senderId,
        type: type,
        text: text,
        card: card,
        media: media,
        replyTo: replyTo,
        createdAt: DateTime.now(),
        readBy: [senderId],
        delivery: ChatMessageDelivery.sending,
      ),
    );
  }

  Future<String?> sendText({
    required String threadId,
    required String text,
    required String senderId,
    String? replyToId,
    ChatReplyTo? replyPreview,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return null;
    final localId = _newLocalId();
    _optimisticOutgoing(
      threadId: threadId,
      localId: localId,
      senderId: senderId,
      type: 'text',
      text: trimmed,
      replyTo: replyPreview,
    );
    _touchThreadAfterOutgoing(threadId, type: 'text', preview: trimmed);
    unawaited(
      _dispatchSend(
        threadId: threadId,
        senderId: senderId,
        type: 'text',
        text: trimmed,
        replyToId: replyToId,
        replyPreview: replyPreview,
        localId: localId,
        createdOptimistic: true,
      ),
    );
    return null;
  }

  Future<String?> sendCard({
    required String threadId,
    required String kind,
    required String refId,
    required String senderId,
    Map<String, dynamic>? snapshot,
    String caption = '',
    String? replyToId,
  }) async {
    final card = {
      'kind': kind,
      'refId': refId,
      if (snapshot != null) 'snapshot': snapshot,
    };
    final localId = _newLocalId();
    _optimisticOutgoing(
      threadId: threadId,
      localId: localId,
      senderId: senderId,
      type: 'card',
      text: caption.trim(),
      card: ChatCardPayload(kind: kind, refId: refId, snapshot: snapshot),
    );
    _touchThreadAfterOutgoing(
      threadId,
      type: 'card',
      preview: _outgoingPreview(
        type: 'card',
        text: caption.trim(),
        card: ChatCardPayload(kind: kind, refId: refId, snapshot: snapshot),
      ),
    );
    unawaited(
      _dispatchSend(
        threadId: threadId,
        senderId: senderId,
        type: 'card',
        text: caption.trim(),
        card: card,
        replyToId: replyToId,
        localId: localId,
        createdOptimistic: true,
      ),
    );
    return null;
  }

  Future<String?> sendMedia({
    required String threadId,
    required String type,
    required String url,
    required String senderId,
    String fileName = '',
    String mimeType = '',
    int? durationSec,
    String? replyToId,
  }) async {
    final media = {
      'url': url,
      if (fileName.isNotEmpty) 'fileName': fileName,
      if (mimeType.isNotEmpty) 'mimeType': mimeType,
      if (durationSec != null) 'durationSec': durationSec,
    };
    final payload = ChatMediaPayload(
      url: url,
      fileName: fileName,
      mimeType: mimeType,
      durationSec: durationSec,
    );
    final localId = _newLocalId();
    _optimisticOutgoing(
      threadId: threadId,
      localId: localId,
      senderId: senderId,
      type: type,
      media: payload,
    );
    _touchThreadAfterOutgoing(
      threadId,
      type: type,
      preview: _outgoingPreview(type: type, media: payload),
    );
    unawaited(
      _dispatchSend(
        threadId: threadId,
        senderId: senderId,
        type: type,
        media: media,
        replyToId: replyToId,
        localId: localId,
        createdOptimistic: true,
      ),
    );
    return null;
  }

  Future<String?> sendLocalMedia({
    required String threadId,
    required String senderId,
    required String type,
    required String localPath,
    String fileName = '',
    String mimeType = '',
    int? durationSec,
    String caption = '',
    String? replyToId,
    ChatReplyTo? replyPreview,
  }) async {
    if (localPath.isEmpty) return null;
    final media = {
      'localPath': localPath,
      'url': '',
      if (fileName.isNotEmpty) 'fileName': fileName,
      if (mimeType.isNotEmpty) 'mimeType': mimeType,
      if (durationSec != null) 'durationSec': durationSec,
    };
    final payload = ChatMediaPayload(
      url: '',
      localPath: localPath,
      fileName: fileName,
      mimeType: mimeType,
      durationSec: durationSec,
    );
    final localId = _newLocalId();
    _optimisticOutgoing(
      threadId: threadId,
      localId: localId,
      senderId: senderId,
      type: type,
      text: caption,
      media: payload,
      replyTo: replyPreview,
    );
    _touchThreadAfterOutgoing(
      threadId,
      type: type,
      preview: _outgoingPreview(type: type, text: caption, media: payload),
    );
    unawaited(
      _dispatchSend(
        threadId: threadId,
        senderId: senderId,
        type: type,
        text: caption,
        media: media,
        replyToId: replyToId,
        replyPreview: replyPreview,
        localId: localId,
        createdOptimistic: true,
      ),
    );
    return null;
  }

  Future<void> retryLocalMessage({
    required String threadId,
    required String localId,
  }) async {
    await ensureOutboxLoaded();
    ChatMessage? msg;
    for (final m in messagesFor(threadId)) {
      if (m.id == localId) {
        msg = m;
        break;
      }
    }
    if (msg == null) return;
    if (msg.delivery != ChatMessageDelivery.failed &&
        msg.delivery != ChatMessageDelivery.pending) {
      return;
    }

    ChatOutboxEntry? entry;
    for (final e in _outbox) {
      if (e.localId == localId) {
        entry = e;
        break;
      }
    }
    entry ??= ChatOutboxEntry(
      localId: localId,
      threadId: threadId,
      senderId: msg.senderId,
      type: msg.type,
      text: msg.text,
      card: msg.card != null
          ? {
              'kind': msg.card!.kind,
              'refId': msg.card!.refId,
              'snapshot': msg.card!.snapshot,
            }
          : null,
      media: msg.media != null
          ? {
              'url': msg.media!.url,
              'fileName': msg.media!.fileName,
              'mimeType': msg.media!.mimeType,
              if (msg.media!.durationSec != null)
                'durationSec': msg.media!.durationSec,
              if (msg.media!.localPath.isNotEmpty)
                'localPath': msg.media!.localPath,
            }
          : null,
      createdAtIso: (msg.createdAt ?? DateTime.now()).toUtc().toIso8601String(),
    );
    if (!_outbox.any((e) => e.localId == localId)) {
      _outbox.add(entry);
      await _persistOutbox();
    }

    await _dispatchSend(
      threadId: entry.threadId,
      senderId: entry.senderId,
      type: entry.type,
      text: entry.text,
      card: entry.card,
      media: entry.media,
      replyToId: entry.replyToId,
      localId: localId,
      createdOptimistic: false,
    );
  }

  Future<String?> react({
    required String threadId,
    required String messageId,
    required String emoji,
    required String userId,
  }) async {
    if (messageId.startsWith('local_')) return null;
    ChatMessage? before;
    for (final m in messagesFor(threadId)) {
      if (m.id == messageId) {
        before = m;
        break;
      }
    }
    if (before != null) {
      _appendMessage(
        threadId,
        before.copyWith(
          reactions: [
            ...before.reactions.where((r) => r.userId != userId),
            if (emoji.isNotEmpty) ChatReaction(userId: userId, emoji: emoji),
          ],
        ),
      );
    }
    final res = await _repo.react(
      threadId: threadId,
      messageId: messageId,
      emoji: emoji,
    );
    if (!res.success) {
      if (before != null) _appendMessage(threadId, before);
      return res.message ?? 'Could not react';
    }
    final data = res.data;
    if (data is Map && data['message'] is Map) {
      final msg = ChatMessage.fromJson(
        Map<String, dynamic>.from(data['message'] as Map),
      );
      _appendMessage(threadId, msg);
    }
    return null;
  }

  Future<String?> forwardMessage({
    required String targetThreadId,
    required ChatMessage message,
    required String senderId,
  }) async {
    switch (message.type) {
      case 'text':
        return sendText(
          threadId: targetThreadId,
          text: message.text,
          senderId: senderId,
        );
      case 'card':
        final card = message.card;
        if (card == null) return 'Nothing to forward';
        return sendCard(
          threadId: targetThreadId,
          kind: card.kind,
          refId: card.refId,
          snapshot: card.snapshot,
          caption: message.text,
          senderId: senderId,
        );
      case 'image':
      case 'video':
      case 'file':
      case 'voice':
        final media = message.media;
        if (media == null || media.url.isEmpty) return 'Nothing to forward';
        return sendMedia(
          threadId: targetThreadId,
          type: message.type,
          url: media.url,
          fileName: media.fileName,
          mimeType: media.mimeType,
          durationSec: media.durationSec,
          senderId: senderId,
        );
      default:
        return 'Cannot forward this message';
    }
  }
}
