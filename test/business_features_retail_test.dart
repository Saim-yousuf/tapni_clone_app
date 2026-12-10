import 'package:flutter_test/flutter_test.dart';
import 'package:tapni_app/utils/business_tools.dart';
import 'package:tapni_app/utils/business_features.dart';

void main() {
  group('Retail / products open feature access', () {
    test('defaults remain; optionals include all other catalog features', () {
      expect(
        kDefaultFeatures['products'],
        containsAll(['products', 'website', 'orders', 'earnings']),
      );
      expect(
        kOptionalFeatures['products'],
        containsAll([
          'loyalty',
          'offers',
          'ads',
          'pickup',
          'delivery',
          'team',
          'rooms',
          'stay_bookings',
          'calendar',
          'staff',
          'pos',
        ]),
      );
    });

    test('no type-based unsupported reason for rooms', () {
      expect(unsupportedFeatureReasonClient('products', 'rooms'), isEmpty);
      expect(unsupportedFeatureReasonClient('products', 'pickup'), isEmpty);
    });

    test('businessTypeLabel distinguishes Retail from Stay', () {
      expect(businessTypeLabel('products'), 'Products / Retail');
      expect(businessTypeLabel('stay'), 'Stay / Hotel');
    });

    test('hub exposes rooms for every type; access open', () {
      final access = BusinessFeatureAccess.fromProfile(
        businessType: 'products',
        businessCategory: 'Retail',
        enabledFeatures: ['products', 'website', 'orders', 'earnings'],
        featuresInitialized: true,
        featuresMap: {
          'rooms': {'state': 'available'},
          'pickup': {'state': 'available'},
        },
      );
      expect(access.businessType, 'products');
      expect(access.isStay, isFalse);
      expect(access.showRooms, isTrue);
      expect(access.isAvailable('pickup'), isTrue);
      expect(access.isAvailable('rooms'), isTrue);
    });

    test('business tools match the business type', () {
      List<String> ids(String type) => businessToolSections(type)
          .expand((s) => s.tools)
          .map((t) => t.id)
          .toList();
      expect(ids('restaurant'), containsAll(['catalog', 'hours', 'ordering', 'pos']));
      expect(ids('services'), containsAll(['catalog', 'schedule', 'calendar']));
      expect(ids('services'), isNot(contains('ordering')));
      expect(ids('stay'), contains('calendar'));
      expect(ids('portfolio'), isNot(contains('loyalty')));
      for (final type in kBusinessTypes) {
        expect(ids(type).toSet().length, ids(type).length);
        expect(ids(type), containsAll(['catalog', 'website', 'details']));
      }
    });
  });
}
