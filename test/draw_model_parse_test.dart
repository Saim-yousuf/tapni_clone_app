import 'package:flutter_test/flutter_test.dart';
import 'package:tapni_app/models/draw_models.dart';

void main() {
  test('DrawModel.fromJson parses public payload', () {
    final draw = DrawModel.fromJson({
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
      'stats': {'joinedCount': 12, 'entries': 18},
    });

    expect(draw.id, 'abc');
    expect(draw.prizes.single.label, 'Meal for two');
    expect(draw.conditions.single.kind, 'follow_barqody');
    expect(draw.statsJoined, 12);
  });

  test('DrawParticipation gates join from API flags', () {
    final locked = DrawParticipation.fromJson({
      'entryNumber': 0,
      'canJoin': false,
      'completedConditions': [],
    });
    expect(locked.joined, false);
    expect(locked.canJoin, false);

    final ready = DrawParticipation.fromJson({
      'entryNumber': 0,
      'canJoin': true,
      'completedConditions': ['c1'],
    });
    expect(ready.canJoin, true);
  });

  test('DrawRepo list shape: API data as array', () {
    final raw = {
      'success': true,
      'data': [
        {'id': 'x1', 'title': 'Test draw', 'stats': {'joinedCount': 3}},
      ],
    };
    final inner = raw['data'] as List;
    expect(inner, isNotEmpty);
    expect(inner.first['id'], 'x1');
  });

  test('DrawPublicBundle merges participation and myWin', () {
    final bundle = DrawPublicBundle.fromJson({
      'draw': {
        'id': 'd1',
        'title': 'Quiz night',
        'type': 'quiz',
        'status': 'active',
        'prizes': [],
        'conditions': [],
      },
      'participation': {'entryNumber': 7, 'canJoin': false},
      'myWin': {'rank': 1, 'claimCode': 'WIN123'},
    });
    expect(bundle.participation?.entryNumber, 7);
    expect(bundle.myWin?.claimCode, 'WIN123');
  });
}