import 'package:flutter/material.dart';
import 'package:tapni_app/l10n/app_localizations.dart';
import 'package:tapni_app/utils/business_features.dart';

/// Localized title/subtitle for [BizTool] rows (e.g. Draws grow tool).
(String title, String subtitle) localizedBizTool(
  BizTool tool,
  AppLocalizations l10n,
) {
  if (tool.id == 'draws') {
    return (l10n.drawsGrowToolTitle, l10n.drawsHubSubtitle);
  }
  return (tool.title, tool.subtitle);
}

class BizTool {
  const BizTool(
    this.id,
    this.title,
    this.subtitle,
    this.icon, {
    this.featureKey,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final String? featureKey;
}

class BizToolSection {
  const BizToolSection(this.title, this.tools);

  final String title;
  final List<BizTool> tools;
}

String businessCatalogName(String? businessType) {
  switch (normalizeBusinessType(businessType)) {
    case 'restaurant':
      return 'Menu';
    case 'services':
      return 'Services';
    case 'stay':
      return 'Rooms & prices';
    case 'portfolio':
      return 'Projects';
    default:
      return 'Products';
  }
}

List<BizToolSection> businessToolSections(String? businessType) {
  final normalized = normalizeBusinessType(businessType);
  final type = normalized.isEmpty ? 'products' : normalized;

  final catalog = BizTool(
    'catalog',
    businessCatalogName(type),
    switch (type) {
      'restaurant' => 'Sections, dishes, prices and add-ons',
      'services' => 'Your services, prices and duration',
      'stay' => 'Room types, nightly price and room count',
      'portfolio' => 'Your work, in sections',
      _ => 'Sections, products, sizes and prices',
    },
    switch (type) {
      'restaurant' => Icons.restaurant_menu_rounded,
      'services' => Icons.design_services_outlined,
      'stay' => Icons.bed_outlined,
      'portfolio' => Icons.photo_library_outlined,
      _ => Icons.inventory_2_outlined,
    },
    featureKey: 'website',
  );

  const website = BizTool(
    'website',
    'Website',
    'Publish, template, design and link',
    Icons.language_rounded,
    featureKey: 'website',
  );
  const hours = BizTool(
    'hours',
    'Opening hours',
    'Days and times you take orders',
    Icons.schedule_rounded,
  );
  const schedule = BizTool(
    'schedule',
    'Booking schedule',
    'Working days, hours and slot length',
    Icons.schedule_rounded,
    featureKey: 'availability',
  );
  const calendar = BizTool(
    'calendar',
    'Calendar',
    'See booked and free times',
    Icons.calendar_month_outlined,
    featureKey: 'calendar',
  );
  const staff = BizTool(
    'staff',
    'Staff',
    'Attendance and specialists',
    Icons.groups_outlined,
    featureKey: 'team',
  );
  const loyalty = BizTool(
    'loyalty',
    'Loyalty',
    'Stamps, points and rewards',
    Icons.card_giftcard_rounded,
    featureKey: 'loyalty',
  );
  const offers = BizTool(
    'offers',
    'Offers & coupons',
    'Discounts at checkout',
    Icons.local_offer_outlined,
    featureKey: 'offers',
  );
  const draws = BizTool(
    'draws',
    'Draws NEW',
    'Giveaways, quiz, vote and more',
    Icons.celebration_outlined,
    featureKey: 'draws',
  );
  const ads = BizTool(
    'ads',
    'Banner ads',
    'Get seen on Explore',
    Icons.campaign_outlined,
    featureKey: 'ads',
  );
  const pos = BizTool(
    'pos',
    'POS connect',
    'Send orders to your kitchen POS',
    Icons.point_of_sale_outlined,
    featureKey: 'pos',
  );
  const details = BizTool(
    'details',
    'Business details',
    'Name, category and location',
    Icons.storefront_outlined,
  );

  final ordering = BizTool(
    'ordering',
    type == 'restaurant' ? 'Pickup & delivery' : 'Delivery settings',
    'Fees, minimum order and areas',
    Icons.delivery_dining_outlined,
  );

  return [
    BizToolSection('Your website', [
      catalog,
      website,
      if (type == 'restaurant' || type == 'products') ...[hours, ordering],
      if (type == 'services') schedule,
    ]),
    BizToolSection('Manage', [
      details,
      if (type == 'services' || type == 'stay') calendar,
      if (type != 'portfolio') staff,
      if (type == 'restaurant') pos,
    ]),
    BizToolSection('Grow', [
      if (type != 'portfolio') ...[loyalty, offers, draws],
      ads,
    ]),
  ];
}
