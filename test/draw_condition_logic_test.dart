import 'package:flutter_test/flutter_test.dart';
import 'package:tapni_app/models/draw_models.dart';

bool canJoinDraw(List<DrawCondition> conditions, List<String> completed) {
  final required = conditions.where((c) => c.required);
  for (final c in required) {
    if (!completed.contains(c.id)) return false;
  }
  return true;
}

void main() {
  test('all required conditions must be completed before join', () {
    final conditions = [
      DrawCondition(
        id: 'a',
        kind: 'follow_barqody',
        label: 'Follow',
        required: true,
      ),
      DrawCondition(
        id: 'b',
        kind: 'invite_friend',
        label: 'Invite',
        required: false,
        bonusEntries: 1,
      ),
    ];

    expect(canJoinDraw(conditions, ['a']), true);
    expect(canJoinDraw(conditions, []), false);
    expect(canJoinDraw(conditions, ['b']), false);
  });
}