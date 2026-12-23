import 'package:flutter/material.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/models/catalog_order.dart';
import 'package:tapni_app/repository/catalog_repo.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';

Future<CatalogOrder?> showDrawOrderPickerSheet(
  BuildContext context, {
  required String businessId,
}) async {
  final l10n = context.l10n;
  final orders =
      await CatalogRepo().getCustomerOrders() ?? const <CatalogOrder>[];
  if (!context.mounted) return null;
  final mine = orders
      .where((o) => o.businessId == businessId)
      .toList()
    ..sort(
      (a, b) => (b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0))
          .compareTo(a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0)),
    );
  return showModalBottomSheet<CatalogOrder>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) {
      if (mine.isEmpty) {
        return Padding(
          padding: DrawRef.sheetPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('No orders at this shop', style: DrawRef.h2),
              const SizedBox(height: 8),
              Text(
                'Place an order from this business first, then come back to enter the draw.',
                style: DrawRef.caption,
              ),
            ],
          ),
        );
      }
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.55,
        minChildSize: 0.35,
        maxChildSize: 0.9,
        builder: (_, scroll) => ListView.builder(
          controller: scroll,
          padding: DrawRef.sheetPadding,
          itemCount: mine.length + 1,
          itemBuilder: (_, i) {
            if (i == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text('Pick your order', style: DrawRef.h2),
              );
            }
            final o = mine[i - 1];
            final label = o.hasToken ? o.tokenLabel : '#${o.id.substring(0, 6)}';
            return ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(label),
              subtitle: Text(
                '${o.totalAmount.toStringAsFixed(0)} · ${drawRefShortDate((o.createdAt ?? DateTime.now()).toLocal(), withTime: true)}',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pop(ctx, o),
            );
          },
        ),
      );
    },
  );
}