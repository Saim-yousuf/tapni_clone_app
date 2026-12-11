import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tapni_app/models/catalog_item.dart';
import 'package:tapni_app/models/explore_business.dart';
import 'package:tapni_app/models/explore_cart.dart';
import 'package:tapni_app/models/profile.dart';
import 'package:tapni_app/providers/explore_cart_provider.dart';
import 'package:tapni_app/repository/auth_repo.dart';
import 'package:tapni_app/screens/explore_item_detail_loader_screen.dart';
import 'package:tapni_app/screens/explore_offer_detail_screen.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/own_catalog_guard.dart';
import 'package:tapni_app/widgets/app_toast.dart';

/// Opens real Explore flows: offer detail → enroll; item → detail page.
class ExploreActions {
  static Future<void> openOffer(
    BuildContext context,
    ExploreOffer offer,
  ) async {
    if (offer.id.isEmpty) return;

    await Navigator.of(context).push(
      AppPageRoute(builder: (_) => ExploreOfferDetailScreen(offer: offer)),
    );
  }

  static Future<void> openCatalogItem(
    BuildContext context,
    ExploreItem item,
  ) async {
    if (item.businessUsername.isEmpty) return;

    await Navigator.of(context).push(
      AppPageRoute(builder: (_) => ExploreItemDetailLoaderScreen(item: item)),
    );
  }

  static Future<void> quickAdd(BuildContext context, ExploreItem item) async {
    if (item.businessUsername.isEmpty) return;
    final cart = context.read<ExploreCartProvider>();
    final res = await AuthRepo().profileByUsername(
      username: item.businessUsername,
    );
    if (!context.mounted) return;
    if (!res.success || res.data is! Map) {
      showAppToast(context, 'Could not add item', kind: AppToastKind.error);
      return;
    }

    final data = Map<String, dynamic>.from(res.data as Map);
    final profile = UserProfile.fromApiJson(
      data['user'] is Map
          ? Map<String, dynamic>.from(data['user'] as Map)
          : data,
    );
    final link = ExploreItemDetailLoaderScreen.findCatalogLink(
      profile.socialLinks,
      item,
    );
    CatalogItem? match;
    for (final c in link?.catalogItems ?? const <CatalogItem>[]) {
      if (c.isActive && c.name.trim() == item.name.trim()) {
        match = c;
        break;
      }
    }
    final businessId = profile.id;
    if (link == null || match == null || businessId == null) {
      showAppToast(
        context,
        'This item is no longer available',
        kind: AppToastKind.warning,
      );
      return;
    }
    if (OwnCatalogGuard.isOwnBusinessOf(
      context,
      businessId: businessId,
      businessUsername: profile.username ?? '',
    )) {
      showAppToast(
        context,
        OwnCatalogGuard.message,
        kind: AppToastKind.warning,
      );
      return;
    }
    if (match.hasConfiguration) {
      await openCatalogItem(context, item);
      return;
    }

    final type = (link.catalogType ?? item.catalogType).trim();
    cart.addItem(
      businessId: businessId,
      businessLinkId: link.id,
      businessName: item.businessName,
      catalogType: type.isEmpty ? 'catalog' : type,
      currency: item.currency,
      catalogItems: link.catalogItems ?? const [],
      line: ExploreCartLine(item: match, quantity: 1),
    );
    showAppToast(
      context,
      '${item.name} added to cart',
      kind: AppToastKind.success,
      duration: const Duration(seconds: 2),
    );
  }
}
