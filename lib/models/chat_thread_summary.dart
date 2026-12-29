class ChatPeerSummary {
  final String id;
  final String username;
  final String name;
  final String profilePhoto;

  const ChatPeerSummary({
    required this.id,
    this.username = '',
    this.name = '',
    this.profilePhoto = '',
  });

  factory ChatPeerSummary.fromJson(Map<String, dynamic> json) {
    return ChatPeerSummary(
      id: json['id']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      profilePhoto: json['profilePhoto']?.toString() ?? '',
    );
  }

  String get displayName => name.trim().isNotEmpty ? name.trim() : username;
}

class ChatThreadSummary {
  final String id;
  final ChatPeerSummary peer;
  final String lastMessagePreview;
  final String lastMessageType;
  final DateTime? lastMessageAt;
  final int unreadCount;

  const ChatThreadSummary({
    required this.id,
    required this.peer,
    this.lastMessagePreview = '',
    this.lastMessageType = 'text',
    this.lastMessageAt,
    this.unreadCount = 0,
  });

  factory ChatThreadSummary.fromJson(Map<String, dynamic> json) {
    final at = json['lastMessageAt'];
    DateTime? parsed;
    if (at != null) {
      parsed = DateTime.tryParse(at.toString());
    }
    return ChatThreadSummary(
      id: json['id']?.toString() ?? '',
      peer: ChatPeerSummary.fromJson(
        Map<String, dynamic>.from(json['peer'] as Map? ?? {}),
      ),
      lastMessagePreview: json['lastMessagePreview']?.toString() ?? '',
      lastMessageType: json['lastMessageType']?.toString() ?? 'text',
      lastMessageAt: parsed,
      unreadCount: int.tryParse('${json['unreadCount']}') ?? 0,
    );
  }
}