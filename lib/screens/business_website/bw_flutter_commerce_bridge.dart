import 'package:tapni_app/models/catalog_item.dart';
import 'package:tapni_app/models/catalog_item_options.dart';
import 'package:tapni_app/models/explore_cart.dart';

/// Validated payload from website → Flutter `addToCart` / `configureItem` bridge.
class BwBridgeAddToCart {
  final ExploreCartLine line;
  final String businessId;
  final String businessLinkId;
  final String businessName;
  final String businessUsername;
  final String catalogType;
  final String currency;
  final String websiteSlug;
  final String bookingMode;
  final bool mealWindows;
  final bool ordersPaused;
  final bool isClosedNow;

  /// When true, Flutter opens the configurator before adding to cart.
  final bool needsConfiguration;

  const BwBridgeAddToCart({
    required this.line,
    required this.businessId,
    required this.businessLinkId,
    required this.businessName,
    required this.businessUsername,
    required this.catalogType,
    required this.currency,
    required this.websiteSlug,
    required this.bookingMode,
    this.mealWindows = false,
    this.ordersPaused = false,
    this.isClosedNow = false,
    this.needsConfiguration = false,
  });
}

/// Ordering flags from website → Flutter (addToCart / openCart).
class BwBridgeSiteOrdering {
  final String businessId;
  final String websiteSlug;
  final bool ordersPaused;
  final bool isClosedNow;

  const BwBridgeSiteOrdering({
    required this.businessId,
    required this.websiteSlug,
    required this.ordersPaused,
    required this.isClosedNow,
  });
}

/// Parses and validates BarqodyBridge / postMessage commerce payloads.
/// Rejects malformed or unauthorized-looking messages without trusting prices.
class BwFlutterCommerceBridge {
  static String _str(dynamic v) => (v?.toString() ?? '').trim();

  static int _qty(dynamic v) {
    if (v is num) return v.round().clamp(1, 999);
    return (int.tryParse(_str(v)) ?? 1).clamp(1, 999);
  }

  static String _catalogType(String websiteType, String catalogType) {
    final c = catalogType.toLowerCase();
    if (c == 'services' || c == 'service') return 'services';
    if (c == 'products' || c == 'product') return 'products';
    if (c == 'menu' || c == 'catalog') return 'menu';
    final w = websiteType.toLowerCase();
    if (w == 'service' || w == 'services') return 'services';
    if (w == 'products' || w == 'product') return 'products';
    if (w == 'portfolio') return 'portfolio';
    return 'menu';
  }

  static String _bookingKind(String mode, Map item) {
    final explicit = _str(item['bookingKind']).toLowerCase();
    if (explicit == 'appointment' || explicit == 'stay' || explicit == 'order') {
      return explicit;
    }
    final m = mode.toLowerCase();
    if (m == 'appointment') return 'appointment';
    if (m == 'stay') return 'stay';
    final hasAppt = _str(item['bookingDate']).isNotEmpty &&
        _str(item['bookingTime']).isNotEmpty;
    if (hasAppt) return 'appointment';
    final hasStay = _str(item['checkInDate']).isNotEmpty &&
        _str(item['checkOutDate']).isNotEmpty;
    if (hasStay) return 'stay';
    return 'order';
  }

  static List<CatalogVariant> _parseVariants(dynamic raw) {
    if (raw is! List) return const [];
    final out = <CatalogVariant>[];
    for (final e in raw) {
      if (e is Map) {
        out.add(CatalogVariant.fromJson(Map<String, dynamic>.from(e)));
      }
    }
    return out;
  }

  static List<CatalogOptionGroup> _parseOptionGroups(dynamic raw) {
    if (raw is! List) return const [];
    final out = <CatalogOptionGroup>[];
    for (final e in raw) {
      if (e is Map) {
        out.add(CatalogOptionGroup.fromJson(Map<String, dynamic>.from(e)));
      }
    }
    return out;
  }

  /// Returns null when the payload must be rejected.
  /// Handles `addToCart` and `configureItem` (opens Flutter configurator).
  static BwBridgeAddToCart? parseAddToCart(Map raw) {
    final action = _str(raw['action']);
    final needsConfiguration = action == 'configureItem';
    if (action != 'addToCart' && !needsConfiguration) return null;

    final itemRaw = raw['item'];
    if (itemRaw is! Map) return null;
    final item = Map<String, dynamic>.from(itemRaw);

    final siteRaw = raw['site'];
    final site = siteRaw is Map
        ? Map<String, dynamic>.from(siteRaw)
        : <String, dynamic>{};

    final businessId = _str(site['businessId']);
    // Require a stable business id — never invent one from the client alone.
    if (businessId.isEmpty || businessId.startsWith('demo:')) return null;

    final catalogItemId = _str(item['catalogItemId'] ?? item['id']);
    final name = _str(item['name']);
    if (name.isEmpty && catalogItemId.isEmpty) return null;

    final websiteType = _str(site['websiteType']);
    final catalogType = _catalogType(
      websiteType,
      _str(site['catalogType']),
    );
    if (catalogType == 'portfolio') return null;

    final bookingMode = _str(site['bookingMode']);
    final bookingKind = _bookingKind(bookingMode, item);

    // Prices from WebView are display-only; server revalidates on placeOrder.
    final priceRaw = item['price'] ?? item['priceValue'] ?? item['startingPrice'];
    final price = priceRaw is num
        ? priceRaw.toDouble()
        : double.tryParse(_str(priceRaw)) ?? 0;

    final variants = _parseVariants(item['variants']);
    final optionGroups = _parseOptionGroups(item['optionGroups']);

    final catalogItem = CatalogItem(
      id: catalogItemId,
      name: name.isNotEmpty ? name : 'Item',
      price: price < 0 ? 0 : price,
      imageUrl: _str(item['image'] ?? item['imageUrl']),
      category: _str(item['category']),
      isActive: true,
      variants: variants,
      optionGroups: optionGroups,
    );

    final optionIds = <String>[];
    final rawOpts = item['optionIds'];
    if (rawOpts is List) {
      for (final e in rawOpts) {
        final s = _str(e);
        if (s.isNotEmpty) optionIds.add(s);
      }
    }

    final line = ExploreCartLine(
      item: catalogItem,
      quantity: _qty(item['quantity']),
      notes: _str(item['notes']),
      bookingDate: _str(item['bookingDate']),
      bookingTime: _str(item['bookingTime']),
      bookingTimeLabel: _str(item['bookingTimeLabel']),
      resourceId: _str(item['resourceId']),
      resourceName: _str(item['resourceName']),
      checkInDate: _str(item['checkInDate']),
      checkOutDate: _str(item['checkOutDate']),
      detailHref: _str(item['detailHref']),
      bookingKind: bookingKind,
      variantId: _str(item['variantId']),
      optionIds: optionIds,
      configurationLabel: _str(item['configurationLabel']),
    );

    if (bookingKind == 'appointment' &&
        (line.bookingDate.isEmpty || line.bookingTime.isEmpty)) {
      return null;
    }
    if (bookingKind == 'stay' &&
        (line.checkInDate.isEmpty || line.checkOutDate.isEmpty)) {
      return null;
    }

    final ordering = _siteOrdering(site);
    return BwBridgeAddToCart(
      line: line,
      businessId: businessId,
      businessLinkId: _str(site['businessLinkId']),
      businessName: _str(site['businessName']).isNotEmpty
          ? _str(site['businessName'])
          : (_str(site['businessUsername']).isNotEmpty
              ? _str(site['businessUsername'])
              : 'Business'),
      businessUsername: _str(site['businessUsername']),
      catalogType: catalogType,
      currency: _str(site['currency']).isNotEmpty
          ? _str(site['currency'])
          : 'PKR',
      websiteSlug: _str(site['websiteSlug']),
      bookingMode: bookingMode,
      mealWindows: _truthy(site['mealWindows']),
      ordersPaused: ordering.ordersPaused,
      isClosedNow: ordering.isClosedNow,
      // Only `configureItem` opens the native sheet. Detail pages that already
      // collected size/options post `addToCart` — do not re-ask via hasConfiguration.
      needsConfiguration: needsConfiguration,
    );
  }

  static bool _truthy(dynamic v) {
    if (v is bool) return v;
    final s = _str(v).toLowerCase();
    return s == 'true' || s == '1' || s == 'yes';
  }

  static BwBridgeSiteOrdering _siteOrdering(Map site) {
    final paused = _truthy(site['ordersPaused']);
    final closed = _truthy(site['isClosedNow']) ||
        (!_truthy(site['isOpenNow']) && site.containsKey('isOpenNow'));
    return BwBridgeSiteOrdering(
      businessId: _str(site['businessId']),
      websiteSlug: _str(site['websiteSlug']),
      ordersPaused: paused,
      isClosedNow: !paused && closed,
    );
  }

  static BwBridgeSiteOrdering? parseOpenCartSite(Map raw) {
    if (_str(raw['action']) != 'openCart') return null;
    final siteRaw = raw['site'];
    if (siteRaw is! Map) return null;
    return _siteOrdering(Map<String, dynamic>.from(siteRaw));
  }

  static bool isOpenCart(Map raw) => _str(raw['action']) == 'openCart';

  /// Row stepper − : decrease qty for a catalog item already in the native cart.
  static BwBridgeAdjustCartQty? parseAdjustCartQty(Map raw) {
    if (_str(raw['action']) != 'adjustCartQty') return null;
    final itemRaw = raw['item'];
    if (itemRaw is! Map) return null;
    final item = Map<String, dynamic>.from(itemRaw);
    final siteRaw = raw['site'];
    final site = siteRaw is Map
        ? Map<String, dynamic>.from(siteRaw)
        : <String, dynamic>{};
    final businessId = _str(site['businessId']);
    if (businessId.isEmpty || businessId.startsWith('demo:')) return null;
    final catalogItemId = _str(item['catalogItemId'] ?? item['id']);
    final name = _str(item['name']);
    if (catalogItemId.isEmpty && name.isEmpty) return null;
    final deltaRaw = item['delta'] ?? raw['delta'] ?? -1;
    final delta = deltaRaw is num
        ? deltaRaw.round()
        : (int.tryParse(_str(deltaRaw)) ?? -1);
    if (delta == 0) return null;
    return BwBridgeAdjustCartQty(
      businessId: businessId,
      businessLinkId: _str(site['businessLinkId']),
      websiteSlug: _str(site['websiteSlug']),
      catalogItemId: catalogItemId,
      name: name,
      delta: delta,
    );
  }
}

/// Decrease (or increase) quantity for a line matching catalog item id / name.
class BwBridgeAdjustCartQty {
  final String businessId;
  final String businessLinkId;
  final String websiteSlug;
  final String catalogItemId;
  final String name;
  final int delta;

  const BwBridgeAdjustCartQty({
    required this.businessId,
    required this.businessLinkId,
    required this.websiteSlug,
    required this.catalogItemId,
    required this.name,
    required this.delta,
  });
}
