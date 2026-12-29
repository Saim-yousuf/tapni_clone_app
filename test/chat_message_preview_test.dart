import 'package:flutter_test/flutter_test.dart';
import 'package:tapni_app/models/chat_message.dart';
import 'package:tapni_app/models/chat_thread_summary.dart';

void main() {
  test('ChatCardPayload reads title from snapshot', () {
    final card = ChatCardPayload.fromJson({
      'kind': 'draw',
      'refId': 'abc',
      'snapshot': {'title': 'Weekend Giveaway', 'subtitle': 'Cozy Cup'},
    });
    expect(card.title, 'Weekend Giveaway');
    expect(card.subtitle, 'Cozy Cup');
  });

  test('ChatThreadSummary parses peer and unread', () {
    final thread = ChatThreadSummary.fromJson({
      'id': 't1',
      'peer': {'id': 'u1', 'name': 'Zain', 'username': 'zain'},
      'lastMessagePreview': 'Hello',
      'unreadCount': 2,
    });
    expect(thread.id, 't1');
    expect(thread.peer.displayName, 'Zain');
    expect(thread.unreadCount, 2);
  });
}