class ChatCardPayload {
  final String kind;
  final String refId;
  final Map<String, dynamic>? snapshot;

  const ChatCardPayload({
    required this.kind,
    this.refId = '',
    this.snapshot,
  });

  factory ChatCardPayload.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const ChatCardPayload(kind: '');
    }
    return ChatCardPayload(
      kind: json['kind']?.toString() ?? '',
      refId: json['refId']?.toString() ?? '',
      snapshot: json['snapshot'] is Map
          ? Map<String, dynamic>.from(json['snapshot'] as Map)
          : null,
    );
  }

  String get title =>
      snapshot?['title']?.toString() ??
      snapshot?['name']?.toString() ??
      kind;

  String get subtitle => snapshot?['subtitle']?.toString() ?? '';

  String? get imageUrl => snapshot?['imageUrl']?.toString();
}

class ChatMediaPayload {
  final String url;
  final String mimeType;
  final String fileName;
  final int? durationSec;
  final String localPath;

  const ChatMediaPayload({
    required this.url,
    this.mimeType = '',
    this.fileName = '',
    this.durationSec,
    this.localPath = '',
  });

  factory ChatMediaPayload.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ChatMediaPayload(url: '');
    return ChatMediaPayload(
      url: json['url']?.toString() ?? '',
      mimeType: json['mimeType']?.toString() ?? '',
      fileName: json['fileName']?.toString() ?? '',
      durationSec: json['durationSec'] is num
          ? (json['durationSec'] as num).toInt()
          : int.tryParse('${json['durationSec']}'),
      localPath: json['localPath']?.toString() ?? '',
    );
  }

  bool get hasLocalFile => localPath.trim().isNotEmpty;

  bool get hasRemoteUrl => url.trim().isNotEmpty;
}

class ChatReplyTo {
  final String messageId;
  final String senderId;
  final String type;
  final String preview;

  const ChatReplyTo({
    required this.messageId,
    this.senderId = '',
    this.type = 'text',
    this.preview = '',
  });

  factory ChatReplyTo.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const ChatReplyTo(messageId: '');
    }
    return ChatReplyTo(
      messageId: json['messageId']?.toString() ?? '',
      senderId: json['senderId']?.toString() ?? '',
      type: json['type']?.toString() ?? 'text',
      preview: json['preview']?.toString() ?? '',
    );
  }
}

class ChatReaction {
  final String userId;
  final String emoji;

  const ChatReaction({required this.userId, required this.emoji});

  factory ChatReaction.fromJson(Map<String, dynamic> json) {
    return ChatReaction(
      userId: json['userId']?.toString() ?? '',
      emoji: json['emoji']?.toString() ?? '',
    );
  }
}

enum ChatMessageDelivery { sending, pending, sent, failed }

class ChatMessage {
  final String id;
  final String threadId;
  final String senderId;
  final String type;
  final String text;
  final ChatCardPayload? card;
  final ChatMediaPayload? media;
  final ChatReplyTo? replyTo;
  final List<ChatReaction> reactions;
  final DateTime? createdAt;
  final List<String> readBy;
  final ChatMessageDelivery? delivery;

  const ChatMessage({
    required this.id,
    required this.threadId,
    required this.senderId,
    this.type = 'text',
    this.text = '',
    this.card,
    this.media,
    this.replyTo,
    this.reactions = const [],
    this.createdAt,
    this.readBy = const [],
    this.delivery,
  });

  bool get isLocal => id.startsWith('local_');

  bool get isAwaitingSend =>
      delivery == ChatMessageDelivery.sending ||
      delivery == ChatMessageDelivery.pending;

  ChatMessage copyWith({
    String? id,
    ChatMessageDelivery? delivery,
    DateTime? createdAt,
    List<String>? readBy,
    List<ChatReaction>? reactions,
    ChatMediaPayload? media,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      threadId: threadId,
      senderId: senderId,
      type: type,
      text: text,
      card: card,
      media: media ?? this.media,
      replyTo: replyTo,
      reactions: reactions ?? this.reactions,
      createdAt: createdAt ?? this.createdAt,
      readBy: readBy ?? this.readBy,
      delivery: delivery ?? this.delivery,
    );
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final at = json['createdAt'];
    return ChatMessage(
      id: json['id']?.toString() ?? '',
      threadId: json['threadId']?.toString() ?? '',
      senderId: json['senderId']?.toString() ?? '',
      type: json['type']?.toString() ?? 'text',
      text: json['text']?.toString() ?? '',
      card: json['card'] != null
          ? ChatCardPayload.fromJson(
              Map<String, dynamic>.from(json['card'] as Map),
            )
          : null,
      media: json['media'] != null
          ? ChatMediaPayload.fromJson(
              Map<String, dynamic>.from(json['media'] as Map),
            )
          : null,
      replyTo: json['replyTo'] != null
          ? ChatReplyTo.fromJson(
              Map<String, dynamic>.from(json['replyTo'] as Map),
            )
          : null,
      reactions: (json['reactions'] as List?)
              ?.whereType<Map>()
              .map((e) => ChatReaction.fromJson(Map<String, dynamic>.from(e)))
              .toList() ??
          const [],
      createdAt: at != null ? DateTime.tryParse(at.toString()) : null,
      readBy: (json['readBy'] as List?)
              ?.map((e) => e.toString())
              .toList(growable: false) ??
          const [],
      delivery: null,
    );
  }

  String get previewLabel {
    if (type == 'card' && card != null) return card!.title;
    if (type == 'image') return 'Photo';
    if (type == 'video') return 'Video';
    if (type == 'voice') return 'Voice message';
    if (type == 'file') {
      final name = media?.fileName ?? '';
      return name.isNotEmpty ? name : 'File';
    }
    return text.trim();
  }

  bool isReadBy(String userId) =>
      readBy.any((id) => id == userId);
}