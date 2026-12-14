import 'package:tapni_app/models/catalog_item.dart';

class ExploreCartLine {
  final CatalogItem item;
  final int quantity;
  final String notes;

  /// Appointment / stay fields from website or native booking sheets.
  final String bookingDate;
  final String bookingTime;

  /// Human label for the slot (e.g. Morning / Evening). Empty for clock slots.
  final String bookingTimeLabel;
  final String resourceId;
  final String resourceName;
  final String checkInDate;
  final String checkOutDate;

  /// Relative detail path from the website (used to reopen booking sheet).
  final String detailHref;

  /// `order` | `appointment` | `stay` (empty = treat as order).
  final String bookingKind;

  /// Selected size / SKU id (menu modifiers).
  final String variantId;

  /// Selected option ids across all groups.
  final List<String> optionIds;

  /// Readable snapshot e.g. "Large · Extra cheese".
  final String configurationLabel;

  const ExploreCartLine({
    required this.item,
    this.quantity = 1,
    this.notes = '',
    this.bookingDate = '',
    this.bookingTime = '',
    this.bookingTimeLabel = '',
    this.resourceId = '',
    this.resourceName = '',
    this.checkInDate = '',
    this.checkOutDate = '',
    this.detailHref = '',
    this.bookingKind = '',
    this.variantId = '',
    this.optionIds = const [],
    this.configurationLabel = '',
  });

  double get unitPrice => item.hasConfiguration
      ? item.configuredUnitPrice(
          variantId: variantId,
          optionIds: optionIds,
        )
      : item.displayPrice;

  int get stayNights {
    final from = DateTime.tryParse(checkInDate.trim());
    final to = DateTime.tryParse(checkOutDate.trim());
    if (from == null || to == null) return 1;
    final nights = (to.difference(from).inHours / 24).round();
    return nights > 0 ? nights : 1;
  }

  double get lineTotal => unitPrice * quantity * stayNights;

  String get displayConfigurationLabel {
    final snap = configurationLabel.trim();
    if (snap.isNotEmpty) return snap;
    if (!item.hasConfiguration) return '';
    return item.configurationLabel(
      variantId: variantId,
      optionIds: optionIds,
    );
  }

  bool get hasAppointment =>
      bookingKind == 'appointment' ||
      (bookingDate.isNotEmpty && bookingTime.isNotEmpty);

  bool get hasStay =>
      bookingKind == 'stay' ||
      (checkInDate.isNotEmpty && checkOutDate.isNotEmpty);

  /// Prefer meal-window label; fall back to clock time.
  String get displayBookingTime {
    final label = bookingTimeLabel.trim();
    if (label.isNotEmpty) return label;
    return bookingTime.trim();
  }

  bool sameIdentityAs(ExploreCartLine other) {
    final sameItem = (item.id.isNotEmpty && item.id == other.item.id) ||
        item.name == other.item.name;
    if (!sameItem) return false;
    final sameConfig = variantId == other.variantId &&
        _sameOptionIds(optionIds, other.optionIds);
    return sameConfig &&
        bookingDate == other.bookingDate &&
        bookingTime == other.bookingTime &&
        resourceId == other.resourceId &&
        checkInDate == other.checkInDate &&
        checkOutDate == other.checkOutDate &&
        bookingKind == other.bookingKind;
  }

  static bool _sameOptionIds(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    final sa = a.map((e) => e.trim()).where((e) => e.isNotEmpty).toList()
      ..sort();
    final sb = b.map((e) => e.trim()).where((e) => e.isNotEmpty).toList()
      ..sort();
    if (sa.length != sb.length) return false;
    for (var i = 0; i < sa.length; i++) {
      if (sa[i] != sb[i]) return false;
    }
    return true;
  }

  ExploreCartLine copyWith({
    int? quantity,
    String? notes,
    String? variantId,
    List<String>? optionIds,
    String? configurationLabel,
    String? bookingTimeLabel,
    String? detailHref,
  }) {
    return ExploreCartLine(
      item: item,
      quantity: quantity ?? this.quantity,
      notes: notes ?? this.notes,
      bookingDate: bookingDate,
      bookingTime: bookingTime,
      bookingTimeLabel: bookingTimeLabel ?? this.bookingTimeLabel,
      resourceId: resourceId,
      resourceName: resourceName,
      checkInDate: checkInDate,
      checkOutDate: checkOutDate,
      detailHref: detailHref ?? this.detailHref,
      bookingKind: bookingKind,
      variantId: variantId ?? this.variantId,
      optionIds: optionIds ?? this.optionIds,
      configurationLabel: configurationLabel ?? this.configurationLabel,
    );
  }
}

/// One store's basket inside the shared Explore cart.
class ExploreCartVendor {
  final String businessId;
  final String businessLinkId;
  final String businessName;
  final String businessUsername;
  final String catalogType;
  final String currency;
  final String websiteSlug;

  /// Catering named day-parts (Morning/Evening). False for clinic / food.
  final bool mealWindows;

  /// Menu storefront: owner paused accepting orders.
  final bool ordersPaused;

  /// Menu storefront: outside weekly hours (browse-only).
  final bool isClosedNow;
  final double deliveryFee;
  final double freeDeliveryAbove;
  final double minOrderAmount;
  final bool acceptPickup;
  final bool acceptDelivery;
  final bool tipsEnabled;
  final bool scheduleOrdersEnabled;
  final List<String> deliveryAreas;
  final int prepTimeMinutes;
  final List<CatalogItem> catalogItems;
  final List<ExploreCartLine> lines;

  const ExploreCartVendor({
    required this.businessId,
    required this.businessLinkId,
    required this.businessName,
    this.businessUsername = '',
    required this.catalogType,
    this.currency = 'PKR',
    this.websiteSlug = '',
    this.mealWindows = false,
    this.ordersPaused = false,
    this.isClosedNow = false,
    this.deliveryFee = 0,
    this.freeDeliveryAbove = 0,
    this.minOrderAmount = 0,
    this.acceptPickup = true,
    this.acceptDelivery = true,
    this.tipsEnabled = false,
    this.scheduleOrdersEnabled = false,
    this.deliveryAreas = const [],
    this.prepTimeMinutes = 0,
    required this.catalogItems,
    required this.lines,
  });

  double get total =>
      lines.fold<double>(0, (sum, line) => sum + line.lineTotal);

  int get itemCount =>
      lines.fold<int>(0, (sum, line) => sum + line.quantity);

  /// Appointment + meal windows — catering packages, not clinic/food.
  bool get isCateringBooking {
    if (lines.isEmpty || !lines.every((line) => line.hasAppointment)) {
      return false;
    }
    if (mealWindows) return true;
    // Fallback when older lines lacked the mealWindows vendor flag.
    return lines.any((line) {
      final label = line.bookingTimeLabel.trim().toLowerCase();
      return label == 'morning' ||
          label == 'evening' ||
          label.contains('morning') ||
          label.contains('evening');
    });
  }

  /// Delivery fee after free-above threshold (0 when free).
  double deliveryFeeForSubtotal(double subtotal) {
    if (deliveryFee <= 0) return 0;
    if (freeDeliveryAbove > 0 && subtotal >= freeDeliveryAbove) return 0;
    return deliveryFee;
  }

  bool get belowMinOrder =>
      minOrderAmount > 0 && total + 1e-9 < minOrderAmount;

  double get minOrderShortfall =>
      belowMinOrder ? (minOrderAmount - total) : 0;

  /// Closed now but owner allows scheduling for later.
  bool get canScheduleWhileClosed =>
      isClosedNow && scheduleOrdersEnabled && !ordersPaused;

  /// Non-null when Place Order / Continue should be hard-blocked.
  /// Closed + schedule enabled is allowed through so checkout can pick a time.
  String? get orderBlockedLabel {
    if (ordersPaused) return 'Orders paused';
    if (isClosedNow && !scheduleOrdersEnabled) return 'Restaurant closed';
    return null;
  }

  ExploreCartVendor copyWith({
    List<CatalogItem>? catalogItems,
    List<ExploreCartLine>? lines,
    String? businessName,
    String? businessUsername,
    String? catalogType,
    String? currency,
    String? websiteSlug,
    bool? mealWindows,
    bool? ordersPaused,
    bool? isClosedNow,
    double? deliveryFee,
    double? freeDeliveryAbove,
    double? minOrderAmount,
    bool? acceptPickup,
    bool? acceptDelivery,
    bool? tipsEnabled,
    bool? scheduleOrdersEnabled,
    List<String>? deliveryAreas,
    int? prepTimeMinutes,
  }) {
    return ExploreCartVendor(
      businessId: businessId,
      businessLinkId: businessLinkId,
      businessName: businessName ?? this.businessName,
      businessUsername: businessUsername ?? this.businessUsername,
      catalogType: catalogType ?? this.catalogType,
      currency: currency ?? this.currency,
      websiteSlug: websiteSlug ?? this.websiteSlug,
      mealWindows: mealWindows ?? this.mealWindows,
      ordersPaused: ordersPaused ?? this.ordersPaused,
      isClosedNow: isClosedNow ?? this.isClosedNow,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      freeDeliveryAbove: freeDeliveryAbove ?? this.freeDeliveryAbove,
      minOrderAmount: minOrderAmount ?? this.minOrderAmount,
      acceptPickup: acceptPickup ?? this.acceptPickup,
      acceptDelivery: acceptDelivery ?? this.acceptDelivery,
      tipsEnabled: tipsEnabled ?? this.tipsEnabled,
      scheduleOrdersEnabled:
          scheduleOrdersEnabled ?? this.scheduleOrdersEnabled,
      deliveryAreas: deliveryAreas ?? this.deliveryAreas,
      prepTimeMinutes: prepTimeMinutes ?? this.prepTimeMinutes,
      catalogItems: catalogItems ?? this.catalogItems,
      lines: lines ?? this.lines,
    );
  }
}

/// Kept for older call sites; prefer [ExploreCartVendor].
@Deprecated('Use ExploreCartVendor')
typedef ExploreCartSession = ExploreCartVendor;
