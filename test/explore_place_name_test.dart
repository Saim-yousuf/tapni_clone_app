import 'package:flutter_test/flutter_test.dart';
import 'package:tapni_app/utils/explore_location.dart';

void main() {
  test('uses an English place name when the city has none', () {
    expect(
      englishPlaceName([null, 'حیدرآباد', 'Hyderabad District']),
      'Hyderabad',
    );
    expect(englishPlaceName(['Karachi', 'کراچی']), 'Karachi');
    expect(englishPlaceName(['São Paulo']), 'São Paulo');
    expect(englishPlaceName(['حیدرآباد']), isNull);
  });
}
