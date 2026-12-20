import 'package:flutter_test/flutter_test.dart';
import 'package:tapni_app/models/draw_models.dart';

int weightedTicketCount(BusinessDraw draw, List<String> completedIds) {
  var tickets = 1;
  for (final c in draw.conditions) {
    if (c.bonusEntries <= 0 || !completedIds.contains(c.id)) continue;
    final cap = c.maxBonus > 0 ? c.maxBonus : 1;
    tickets += cap * c.bonusEntries;
  }
  return tickets;
}

void main() {
  test('bonus conditions increase ticket count', () {
    const draw = BusinessDraw(
      id: '1',
      type: 'social_giveaway',
      status: 'active',
      title: 'Test',
      conditions: [
        DrawCondition(
          id: 'invite',
          kind: 'invite_friend',
          bonusEntries: 1,
          maxBonus: 3,
        ),
      ],
    );
    expect(weightedTicketCount(draw, const []), 1);
    expect(weightedTicketCount(draw, const ['invite']), 4);
  });
}