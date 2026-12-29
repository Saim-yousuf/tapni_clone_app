import 'package:flutter_test/flutter_test.dart';
import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/utils/draw_social_links.dart';

void main() {
  const conditions = [
    DrawCondition(id: 'follow', kind: 'follow_barqody', label: 'Follow'),
    DrawCondition(
      id: 'a',
      kind: 'open_instagram',
      label: 'Visit Instagram · Shop',
      detail: 'https://instagram.com/shop',
    ),
    DrawCondition(
      id: 'b',
      kind: 'open_instagram',
      label: 'Visit Instagram · Owner',
      detail: 'https://instagram.com/owner',
    ),
  ];

  test('all required keeps every link as its own step', () {
    expect(mergeAnyOneLinks(conditions, {}).length, 3);
  });

  test('any one merges the links into a single step', () {
    final merged = mergeAnyOneLinks(conditions, {'open_instagram'});
    expect(merged.map((c) => c.id), ['follow', 'a']);
    expect(merged.last.label, 'Visit any one Instagram');
    expect(
      drawConditionLinks(DrawCondition.fromJson(merged.last.toJson()))
          .map((l) => l.url),
      ['https://instagram.com/shop', 'https://instagram.com/owner'],
    );
  });

  test('a single link is never merged', () {
    final single = conditions.sublist(0, 2);
    expect(repeatedSocialKinds(single), isEmpty);
    expect(mergeAnyOneLinks(single, {'open_instagram'}).last.meta, isNull);
  });
}
