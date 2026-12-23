import 'package:flutter_test/flutter_test.dart';
import 'package:tapni_app/models/draw_models.dart';

void main() {
  test('BusinessDraw.fromJson parses public payload', () {
    final draw = BusinessDraw.fromJson({
      'id': 'abc',
      'title': 'Win a burger',
      'type': 'social_giveaway',
      'status': 'active',
      'prizes': [
        {'rank': 1, 'label': 'Meal for two'},
      ],
      'conditions': [
        {
          'id': 'c1',
          'kind': 'follow_barqody',
          'label': 'Follow host',
          'required': true,
        },
      ],
      'stats': {'joinedCount': 12, 'totalEntries': 18},
    });

    expect(draw.id, 'abc');
    expect(draw.prizes.single.label, 'Meal for two');
    expect(draw.conditions.single.kind, 'follow_barqody');
    expect(draw.joinedCount, 12);
  });

  test('DrawParticipation gates join from API flags', () {
    final locked = DrawParticipation.fromJson({
      'entryNumber': 0,
      'canJoin': false,
      'completedConditions': [],
    });
    expect(locked.hasJoined, false);
    expect(locked.canJoin, false);

    final ready = DrawParticipation.fromJson({
      'entryNumber': 0,
      'canJoin': true,
      'completedConditions': ['c1'],
    });
    expect(ready.canJoin, true);
  });

  test('ExploreDrawCard parses explore slice item', () {
    final card = ExploreDrawCard.fromJson({
      'id': 'x1',
      'title': 'Test draw',
      'businessName': 'Cozy Cup',
      'joinedCount': 3,
    });
    expect(card.id, 'x1');
    expect(card.businessName, 'Cozy Cup');
    expect(card.joinedCount, 3);
  });

  test('DrawWinner parses claim fields', () {
    final win = DrawWinner.fromJson({
      'rank': 1,
      'claimCode': 'WIN123',
    });
    expect(win.rank, 1);
    expect(win.claimCode, 'WIN123');
  });
}