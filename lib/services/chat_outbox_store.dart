import 'dart:convert';

import 'package:tapni_app/utils/preference_helper.dart';

class ChatOutboxEntry {
  final String localId;
  final String threadId;
  final String senderId;
  final String type;
  final String text;
  final Map<String, dynamic>? card;
  final Map<String, dynamic>? media;
  final String? replyToId;
  final String createdAtIso;

  const ChatOutboxEntry({
    required this.localId,
    required this.threadId,
    required this.senderId,
    required this.type,
    this.text = '',
    this.card,
    this.media,
    this.replyToId,
    required this.createdAtIso,
  });

  Map<String, dynamic> toJson() => {
    'localId': localId,
    'threadId': threadId,
    'senderId': senderId,
    'type': type,
    'text': text,
    if (card != null) 'card': card,
    if (media != null) 'media': media,
    if (replyToId != null && replyToId!.isNotEmpty) 'replyToId': replyToId,
    'createdAtIso': createdAtIso,
  };

  factory ChatOutboxEntry.fromJson(Map<String, dynamic> json) {
    return ChatOutboxEntry(
      localId: json['localId']?.toString() ?? '',
      threadId: json['threadId']?.toString() ?? '',
      senderId: json['senderId']?.toString() ?? '',
      type: json['type']?.toString() ?? 'text',
      text: json['text']?.toString() ?? '',
      card: json['card'] is Map
          ? Map<String, dynamic>.from(json['card'] as Map)
          : null,
      media: json['media'] is Map
          ? Map<String, dynamic>.from(json['media'] as Map)
          : null,
      replyToId: json['replyToId']?.toString(),
      createdAtIso: json['createdAtIso']?.toString() ?? '',
    );
  }
}

class ChatOutboxStore {
  ChatOutboxStore._();

  static const _key = 'chat_outbox_v1';

  static Future<List<ChatOutboxEntry>> load() async {
    final raw = SharedPrefHelper.getString(_key);
    if (raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((e) => ChatOutboxEntry.fromJson(Map<String, dynamic>.from(e)))
          .where((e) => e.localId.isNotEmpty && e.threadId.isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  static Future<void> save(List<ChatOutboxEntry> entries) async {
    final json = jsonEncode(entries.map((e) => e.toJson()).toList());
    await SharedPrefHelper.putString(_key, json);
  }
}
