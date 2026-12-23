import 'package:flutter_test/flutter_test.dart';
import 'package:tapni_app/utils/api_endpoint.dart';
import 'package:tapni_app/utils/draw_deep_link.dart';

void main() {
  test('parses barqody app scheme', () {
    final link = DrawDeepLink.tryParse('barqody://draw/abc123');
    expect(link?.drawId, 'abc123');
  });

  test('parses https web path', () {
    final link = DrawDeepLink.tryParse('https://barqody.com/draw/xyz99');
    expect(link?.drawId, 'xyz99');
  });

  test('webUrl matches share pattern', () {
    Api.baseUrl = 'https://example.test';
    expect(DrawDeepLink.webUrl('id1'), 'https://example.test/draw/id1');
  });
}