import 'package:flutter_test/flutter_test.dart';
import 'package:tapni_app/models/chat_message.dart';
import 'package:tapni_app/providers/chat_provider.dart';

ChatMessage msg(
  String id, {
  String text = 'ok',
  String sender = 'me',
  ChatMessageDelivery? delivery,
  int minute = 0,
}) => ChatMessage(
  id: id,
  threadId: 't',
  senderId: sender,
  text: text,
  delivery: delivery,
  createdAt: DateTime(2026, 12, 24, 17, minute),
);

List<String> ids(List<ChatMessage> current, List<ChatMessage> incoming) =>
    ChatProvider.withoutEchoes(current, incoming).map((m) => m.id).toList();

void main() {
  final sending = msg(
    'local_1',
    delivery: ChatMessageDelivery.sending,
    minute: 30,
  );

  test('server copy of a message still being sent is hidden', () {
    expect(ids([sending], [msg('s1', minute: 30)]), isEmpty);
  });

  test('one send hides only one copy', () {
    expect(ids([sending], [msg('s1', minute: 30), msg('s2', minute: 30)]), [
      's2',
    ]);
  });

  test('known, older and peer messages stay', () {
    expect(ids([msg('s0'), sending], [msg('s0')]), ['s0']);
    expect(ids([sending], [msg('s3', minute: 1)]), ['s3']);
    expect(ids([sending], [msg('p1', sender: 'peer', minute: 30)]), ['p1']);
  });

  test('nothing is hidden once the send has finished or failed', () {
    final failed = msg('local_2', delivery: ChatMessageDelivery.failed);
    expect(ids([failed], [msg('s1')]), ['s1']);
  });
}
