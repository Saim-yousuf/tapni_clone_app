import 'package:flutter_test/flutter_test.dart';
import 'package:tapni_app/models/catalog_item.dart';
import 'package:tapni_app/models/explore_cart.dart';

void main() {
  final room = CatalogItem.fromJson({'name': 'Standard Room', 'price': 4500});

  test('stay line total counts every night', () {
    final line = ExploreCartLine(
      item: room,
      checkInDate: '2026-12-21',
      checkOutDate: '2026-12-23',
    );
    expect(line.stayNights, 2);
    expect(line.lineTotal, 9000);
  });

  test('normal line ignores nights', () {
    final line = ExploreCartLine(item: room, quantity: 3);
    expect(line.lineTotal, 13500);
  });
}
