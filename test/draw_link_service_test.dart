import 'package:flutter_test/flutter_test.dart';
import 'package:tapni_app/services/draw_link_service.dart';
import 'package:tapni_app/utils/draw_deep_link.dart';

void main() {
  test('pending draw id can be set from deep link parse', () {
    final link = DrawDeepLink.tryParse('https://barqody.com/draw/testDraw99');
    expect(link?.drawId, 'testDraw99');
  });

  test('DrawLinkService exposes pending id field', () {
    expect(DrawLinkService.pendingDrawId, isNull);
  });
}