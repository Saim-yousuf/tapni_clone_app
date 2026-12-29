import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tapni_app/models/explore_business.dart';
import 'package:tapni_app/providers/chat_provider.dart';
import 'package:tapni_app/providers/profile_provider.dart';
import 'package:tapni_app/repository/explore_repo.dart';
import 'package:tapni_app/services/chat_share.dart';
import 'package:tapni_app/utils/explore_location.dart';
import 'package:tapni_app/utils/money_format.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/widgets/cached_app_image.dart';
import 'package:tapni_app/widgets/chat_ui.dart';
import 'package:tapni_app/widgets/sheet_scaffold.dart';

String _exploreTypeForCardKind(String kind) {
  switch (kind) {
    case 'menu_item':
      return 'food';
    case 'service':
      return 'services';
    case 'portfolio':
      return 'portfolio';
    case 'product':
    default:
      return 'products';
  }
}

Future<void> showChatPickCatalogSheet(
  BuildContext context, {
  required String threadId,
  required String cardKind,
}) async {
  await showAppModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) =>
        _ChatPickCatalogSheet(threadId: threadId, cardKind: cardKind),
  );
}

class _ChatPickCatalogSheet extends StatefulWidget {
  final String threadId;
  final String cardKind;

  const _ChatPickCatalogSheet({required this.threadId, required this.cardKind});

  @override
  State<_ChatPickCatalogSheet> createState() => _ChatPickCatalogSheetState();
}

class _ChatPickCatalogSheetState extends State<_ChatPickCatalogSheet> {
  final _repo = ExploreRepo();
  final _search = TextEditingController();
  Timer? _debounce;
  bool _loading = true;
  String? _error;
  List<ExploreItem> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
    _search.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _load);
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final loc = await ExploreLocation.load();
    final res = await _repo.getNearby(
      lat: loc?.latitude,
      lng: loc?.longitude,
      radiusKm: (loc?.radiusKm ?? 25).toDouble(),
      q: _search.text.trim().isEmpty ? null : _search.text.trim(),
      type: _exploreTypeForCardKind(widget.cardKind),
      limit: 30,
    );
    if (!mounted) return;
    if (!res.success) {
      setState(() {
        _loading = false;
        _error = res.message ?? 'Could not search';
      });
      return;
    }
    final parsed = _repo.parseNearby(res.data);
    setState(() {
      _loading = false;
      _items = [...parsed.items, ...parsed.deals];
      _error = _items.isEmpty ? 'No items found' : null;
    });
  }

  Future<void> _send(ExploreItem item) async {
    final kind = ChatShare.catalogKindForType(item.catalogType);
    final snapshot = ChatShare.exploreItemOnlySnapshot(item);
    final senderId = context.read<ProfileProvider>().profile.id ?? '';
    Navigator.of(context).pop();
    unawaited(
      context.read<ChatProvider>().sendCard(
        threadId: widget.threadId,
        kind: kind,
        refId: item.id,
        snapshot: snapshot,
        senderId: senderId,
      ),
    );
    if (!mounted) return;
    showAppToast(context, 'Sending…', kind: AppToastKind.info);
  }

  @override
  Widget build(BuildContext context) {
    return ChatSheet(
      title: 'Pick item',
      heightFactor: 0.86,
      child: Column(
        children: [
          ChatSearchField(
            controller: _search,
            hint: 'Search menu, products, services…',
          ),
          Expanded(
            child: _loading
                ? const ChatLoader()
                : _error != null && _items.isEmpty
                ? ChatEmptyState(icon: Icons.search_off_rounded, title: _error!)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    itemCount: _items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final item = _items[i];
                      return ChatRowTile(
                        title: item.name,
                        subtitle: item.price > 0
                            ? '${item.businessName} · ${formatMoney(item.price, currency: item.currency)}'
                            : item.businessName,
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(WaUi.radiusSm),
                          child: SizedBox(
                            width: 48,
                            height: 48,
                            child: item.image != null && item.image!.isNotEmpty
                                ? CachedAppImage(
                                    url: item.image!,
                                    fit: BoxFit.cover,
                                  )
                                : const ColoredBox(
                                    color: WaUi.surface,
                                    child: Icon(
                                      Icons.storefront_outlined,
                                      color: WaUi.secondaryText,
                                    ),
                                  ),
                          ),
                        ),
                        onTap: () => _send(item),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
