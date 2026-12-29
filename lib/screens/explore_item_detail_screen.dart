import 'package:tapni_app/widgets/cached_app_image.dart';
import 'package:tapni_app/widgets/profile_photo_avatar.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/models/business_review.dart';
import 'package:tapni_app/models/catalog_item.dart';
import 'package:tapni_app/models/explore_business.dart';
import 'package:tapni_app/models/explore_cart.dart';
import 'package:tapni_app/models/profile.dart';
import 'package:tapni_app/models/social_link.dart';
import 'package:tapni_app/providers/explore_cart_provider.dart';
import 'package:tapni_app/repository/review_repo.dart';
import 'package:tapni_app/screens/explore_cart_screen.dart';
import 'package:tapni_app/screens/scanned_profile_screen.dart';
import 'package:tapni_app/utils/constant.dart';
import 'package:tapni_app/utils/money_format.dart';
import 'package:tapni_app/utils/own_catalog_guard.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/profile_reviews_section.dart';
import 'package:tapni_app/widgets/reward_hint.dart';
import 'package:tapni_app/models/cart_line_item.dart';
import 'package:tapni_app/models/catalog_order.dart';
import 'package:tapni_app/repository/catalog_repo.dart';
import 'package:tapni_app/screens/catalog/order_placed_screen.dart';
import 'package:tapni_app/screens/catalog/service_booking_cart_screen.dart';
import 'package:tapni_app/widgets/service_booking_sheet.dart';
import 'package:tapni_app/widgets/stay_booking_sheet.dart';
import 'package:tapni_app/utils/app_motion.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';
import 'package:tapni_app/widgets/catalog_item_configurator_sheet.dart';
import 'package:tapni_app/widgets/catalog_size_chips.dart';
import 'package:tapni_app/widgets/wa_primary_button.dart';
import 'package:tapni_app/providers/profile_provider.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/services/chat_share.dart';

class ExploreItemDetailScreen extends StatefulWidget {
  final ExploreItem exploreItem;
  final CatalogItem catalogItem;
  final UserProfile profile;
  final SocialLink catalogLink;
  final String catalogType;

  const ExploreItemDetailScreen({
    super.key,
    required this.exploreItem,
    required this.catalogItem,
    required this.profile,
    required this.catalogLink,
    required this.catalogType,
  });

  @override
  State<ExploreItemDetailScreen> createState() =>
      _ExploreItemDetailScreenState();
}

class _ExploreItemDetailScreenState extends State<ExploreItemDetailScreen> {
  final _repo = ReviewRepo();
  final _notesCtrl = TextEditingController();
  int _qty = 1;
  String? _selectedVariantId;

  List<BusinessReview> _reviews = [];
  bool _loadingReviews = true;
  String? _reviewsError;

  bool get _isService => widget.catalogType == 'services';
  bool get _isProducts => widget.catalogType == 'products';
  bool get _isStay =>
      widget.exploreItem.section == 'stays' ||
      widget.profile.businessType == 'stay';

  CatalogItem get _item => widget.catalogItem.withResolvedOptionGroups(
        widget.catalogLink.catalogModifierGroups ?? const [],
      );

  ExploreItem get _explore => widget.exploreItem;

  String get _businessName =>
      widget.profile.businessName?.trim().isNotEmpty == true
          ? widget.profile.businessName!.trim()
          : widget.profile.name;

  String get _address {
    final fromProfile = widget.profile.businessAddress?.trim() ?? '';
    if (fromProfile.isNotEmpty) return fromProfile;
    return _explore.businessAddress.trim();
  }

  String get _currency =>
      resolveCurrency(
        currency: widget.exploreItem.currency.isNotEmpty
            ? widget.exploreItem.currency
            : widget.profile.currency,
        country: widget.profile.country,
      );

  double get _unitPrice {
    if (_item.activeVariants.isNotEmpty) {
      return _item.configuredUnitPrice(variantId: _selectedVariantId);
    }
    return _item.hasConfiguration
        ? _item.startingPrice
        : _item.displayPrice;
  }

  String get _priceLabel {
    final unit = _unitPrice;
    if (_item.activeVariants.isNotEmpty && _selectedVariantId != null) {
      return unit > 0
          ? formatMoney(unit, currency: _currency)
          : 'Free';
    }
    if (_item.hasConfiguration) {
      if (_item.startingPrice > 0) {
        return 'From ${formatMoney(_item.startingPrice, currency: _currency)}';
      }
      return 'From Free';
    }
    if (_item.displayPrice > 0) {
      return formatMoney(_item.displayPrice, currency: _currency);
    }
    return _isService ? 'Contact for price' : 'Free';
  }

  @override
  void initState() {
    super.initState();
    final vs = _item.activeVariants;
    if (vs.isNotEmpty) {
      // Default to cheapest size (popular food apps).
      var best = vs.first;
      for (final v in vs) {
        if (v.price < best.price) best = v;
      }
      _selectedVariantId = best.id;
    }
    _loadReviews();
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadReviews() async {
    final businessId = widget.profile.id;
    if (businessId == null || businessId.isEmpty) return;

    setState(() {
      _loadingReviews = true;
      _reviewsError = null;
    });

    final res = await _repo.listReviews(
      businessId: businessId,
      targetType: 'catalog_item',
      targetId: _item.name,
    );

    if (!mounted) return;

    if (!res.success) {
      setState(() {
        _loadingReviews = false;
        _reviewsError = res.message ?? 'Could not load reviews';
      });
      return;
    }

    setState(() {
      _loadingReviews = false;
      _reviews = _repo.parseReviews(res.data);
    });
  }

  Future<void> _writeReview() async {
    final businessId = widget.profile.id;
    if (businessId == null) return;

    final result = await showWriteReviewSheet(
      context,
      title: 'Review ${_item.name}',
    );
    if (result == null) return;

    final res = await _repo.upsertReview(
      targetType: 'catalog_item',
      targetId: _item.name,
      businessId: businessId,
      rating: result.rating,
      text: result.text,
      targetLabel: _item.name,
    );

    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    showAppToastMessenger(
          messenger,
          res.success
                  ? 'Review saved'
                  : (res.message ?? 'Could not save review'),
          kind: res.success ? AppToastKind.success : AppToastKind.error, duration: const Duration(seconds: 2),
        );
    if (res.success) _loadReviews();
  }

  void _openBusiness() {
    final username = widget.profile.username ?? _explore.businessUsername;
    if (username == null || username.isEmpty) return;
    Navigator.of(context).push(
      AppPageRoute(
        builder: (_) => ScannedProfileScreen(username: username),
      ),
    );
  }

  Future<void> _onPrimaryAction() async {
    final businessId = widget.profile.id;
    if (businessId == null) return;

    if (OwnCatalogGuard.isOwnBusinessOf(
      context,
      businessId: businessId,
      businessUsername: widget.profile.username ?? '',
    )) {
      showAppToast(
        context,
        OwnCatalogGuard.message,
        kind: AppToastKind.warning,
      );
      return;
    }

    if (_isService) {
      final result = await showServiceBookingSheet(
        context: context,
        item: _item,
        businessId: businessId,
        businessLinkId: widget.catalogLink.id,
        businessName: _businessName,
        currency: _currency,
        allowLater: false,
      );
      if (result == null || !mounted) return;

      final cartItems = widget.catalogLink.catalogItems ?? [_item];
      final itemIndex = cartItems.indexWhere((i) => i.name == _item.name);
      final index = itemIndex >= 0 ? itemIndex : 0;
      final items = itemIndex >= 0 ? cartItems : [_item];

      await Navigator.of(context).push(
        AppPageRoute(
          builder: (_) => ServiceBookingCartScreen(
            catalogItems: items,
            initialCart: [
              CartLineItem(
                itemIndex: index,
                quantity: _qty,
                notes: _notesCtrl.text.trim(),
                bookingDate: result.bookingDate,
                bookingTime: result.bookingTime,
                resourceId: result.resourceId,
                resourceName: result.resourceName,
              ),
            ],
            businessId: businessId,
            businessLinkId: widget.catalogLink.id,
            businessName: _businessName,
            businessUsername: widget.profile.username ?? _businessName,
            currency: _currency,
          ),
        ),
      );
      return;
    }

    if (_isProducts || _isStay) {
      final room = await findRoomResourceForItem(
        businessId: businessId,
        item: _item,
      );
      if (room != null) {
        final stay = await showStayBookingSheet(
          context: context,
          item: _item,
          businessId: businessId,
          businessLinkId: widget.catalogLink.id,
          businessName: _businessName,
          currency: _currency,
          room: room,
        );
        if (stay == null || !mounted || !stay.bookNow) return;

        final res = await CatalogRepo().placeOrder(
          businessId: businessId,
          businessLinkId: widget.catalogLink.id,
          catalogType: 'products',
          bookingKind: 'stay',
          resourceId: stay.resourceId,
          checkInDate: stay.checkInDate,
          checkOutDate: stay.checkOutDate,
          items: [
            {
              'name': _item.name,
              'price': _item.displayPrice,
              'quantity': 1,
              if (_item.imageUrl.isNotEmpty) 'image': _item.imageUrl,
              'notes': '${stay.nights} night(s) · ${stay.resourceName}',
            },
          ],
        );
        if (!mounted) return;
        if (!res.success) {
          showAppToast(
                context,
                res.message ?? 'Could not book stay',
                kind: AppToastKind.error,
              );
          return;
        }
        String? customerUsername;
        try {
          customerUsername = context.read<ProfileProvider>().profile.username;
        } catch (_) {}
        await Navigator.of(context).push(
          AppPageRoute(
            builder: (_) => OrderPlacedScreen(
              token: CatalogOrder.tokenFromApi(res.data),
              customerUsername: customerUsername,
              businessUsername: widget.profile.username,
              businessName: _businessName,
              totalItems: 1,
              totalAmount: _item.displayPrice * stay.nights,
              currency: _currency,
              bookingKind: 'stay',
              orderId: CatalogOrder.idFromApi(res.data),
              businessId: businessId,
            ),
          ),
        );
        return;
      }
      if (_isStay) {
        if (!mounted) return;
        showAppToast(
          context,
          'This room cannot be booked online yet. Please contact the business.',
          kind: AppToastKind.warning,
        );
        return;
      }
    }

    ExploreCartLine line = ExploreCartLine(
      item: _item,
      quantity: _qty,
      notes: _notesCtrl.text.trim(),
    );
    if (_item.hasConfiguration) {
      final needsOptions = _item.activeOptionGroups.isNotEmpty;
      final hasSizes = _item.activeVariants.isNotEmpty;
      // Size already chosen on this screen — only open sheet for toppings /
      // modifiers (popular food-app flow).
      if (needsOptions) {
        final configured = await showCatalogItemConfiguratorSheet(
          context: context,
          item: _item,
          currency: _currency,
          initialQuantity: _qty,
          initialNotes: _notesCtrl.text.trim(),
          initialVariantId: _selectedVariantId,
        );
        if (configured == null || !mounted) return;
        line = configured.toCartLine(_item);
      } else if (hasSizes) {
        final vid = (_selectedVariantId ?? _item.activeVariants.first.id).trim();
        line = ExploreCartLine(
          item: _item,
          quantity: _qty,
          notes: _notesCtrl.text.trim(),
          variantId: vid,
          configurationLabel: _item.configurationLabel(variantId: vid),
        );
      }
    }

    final cart = context.read<ExploreCartProvider>();
    cart.addItem(
      businessId: businessId,
      businessLinkId: widget.catalogLink.id,
      businessName: _businessName,
      catalogType:
          widget.catalogType.isNotEmpty ? widget.catalogType : 'catalog',
      currency: _currency,
      catalogItems: widget.catalogLink.catalogItems ?? const [],
      line: line,
    );

    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    showAppToastMessenger(
          messenger,
          '${_item.name} added to cart',
          kind: AppToastKind.success, duration: const Duration(seconds: 2),
        );
  }

  @override
  Widget build(BuildContext context) {
    final image = _item.imageUrl.trim().isNotEmpty
        ? _item.imageUrl.trim()
        : (_explore.image ?? '').trim();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverLayoutBuilder(
                  builder: (context, constraints) => SliverAppBar(
                  expandedHeight: 300,
                  pinned: true,
                  surfaceTintColor: Colors.transparent,
                  centerTitle: true,
                  title: AnimatedOpacity(
                    opacity: constraints.scrollOffset > 210 ? 1 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: Text(
                      _item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: WaUi.bodyMedium.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                  ),
                  backgroundColor: Colors.white,
                  foregroundColor: WaUi.primaryText,
                  leading: Center(
                    child: CircleBackButton(
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                  ),
                  actions: [
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: CircleAssetButton(
                        asset: 'assets/images/png/bag-icon.png',
                        child: const Icon(
                          Icons.ios_share_rounded,
                          size: 18,
                          color: Colors.black,
                        ),
                        onTap: () async {
                          final kind =
                              ChatShare.catalogKindForType(widget.catalogType);
                          final snap = ChatShare.exploreItemSnapshot(
                            exploreItem: _explore,
                            catalogItem: _item,
                            businessName: _businessName,
                            username: widget.profile.username ?? '',
                            catalogType: widget.catalogType,
                            currency: _currency,
                          );
                          await ChatShare.sendCard(
                            context,
                            kind: kind,
                            refId: _item.id,
                            snapshot: snap,
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Consumer<ExploreCartProvider>(
                        builder: (context, cart, _) {
                          return CircleAssetButton(
                            asset: 'assets/images/png/bag-icon.png',
                            count: cart.itemCount,
                            onTap: () {
                              final messenger = ScaffoldMessenger.of(context);
                              messenger.hideCurrentSnackBar();
                              if (cart.isEmpty) {
                                messenger.clearSnackBars();
                                showAppToastMessenger(
                                  messenger,
                                  'Your cart is empty',
                                  kind: AppToastKind.warning,
                                  duration: const Duration(seconds: 2),
                                );
                                return;
                              }
                              Navigator.of(context).push(
                                AppPageRoute(
                                  builder: (_) => const ExploreCartScreen(),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: image.isNotEmpty
                        ? CachedAppImage(
                            url: image,
                            fit: BoxFit.cover,
                            error: _heroFallback(),
                          )
                        : _heroFallback(),
                  ),
                ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                _item.name,
                                style: WaUi.headline.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 24,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            _chip(
                              _isStay
                                  ? 'Room'
                                  : (_isService ? 'Service' : 'Item'),
                              icon: _isStay
                                  ? Icons.hotel_outlined
                                  : (_isService
                                      ? Icons.handyman_outlined
                                      : Icons.fastfood_outlined),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        AnimatedSwitcher(
                          duration: AppMotion.content,
                          switchInCurve: AppMotion.easeOut,
                          switchOutCurve: AppMotion.easeIn,
                          child: Text(
                            _priceLabel,
                            key: ValueKey(_priceLabel),
                            style: WaUi.headline.copyWith(
                              fontWeight: FontWeight.w800,
                              fontSize: 22,
                            ),
                          ),
                        ),
                        if (!_isStay &&
                            !_isService &&
                            (widget.profile.id ?? '').isNotEmpty)
                          RewardHint(
                            businessId: widget.profile.id!,
                            businessName: _businessName,
                            itemId: _item.id,
                          ),
                        if (_item.activeVariants.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          Text(
                            'Size',
                            style: WaUi.bodyMedium.copyWith(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 10),
                          CatalogSizeChips(
                            variants: _item.activeVariants,
                            selectedId: _selectedVariantId,
                            currency: _currency,
                            onSelected: (id) =>
                                setState(() => _selectedVariantId = id),
                          ),
                        ],
                        if (_item.activeOptionGroups.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Material(
                            color: BarqodyChrome.fieldFill,
                            borderRadius: BorderRadius.circular(16),
                            child: InkWell(
                              onTap: _onPrimaryAction,
                              borderRadius: BorderRadius.circular(16),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  14,
                                  14,
                                  10,
                                  14,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Customize',
                                            style: WaUi.bodyMedium.copyWith(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 15,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            _item.activeOptionGroups
                                                .map((g) => g.name)
                                                .join(' · '),
                                            style: WaUi.body.copyWith(
                                              color: WaUi.secondaryText,
                                              height: 1.35,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      color: WaUi.secondaryText,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        _businessCard(),
                        const SizedBox(height: 18),
                        _metaChips(),
                        const SizedBox(height: 20),
                        Text(
                          'Description',
                          style: WaUi.bodyMedium.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _item.description.trim().isNotEmpty
                              ? _item.description
                              : (_isService
                                  ? 'No service description added yet.'
                                  : 'No item description added yet.'),
                          style: WaUi.body.copyWith(
                            color: WaUi.secondaryText,
                            height: 1.45,
                          ),
                        ),
                        if (!_isService && !_isStay) ...[
                          const SizedBox(height: 22),
                          Text(
                            context.l10n.specialInstructions,
                            style: WaUi.bodyMedium.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _notesCtrl,
                            maxLines: 3,
                            decoration: WaUi.fieldDecoration(
                              hintText: context.l10n.itemNoteHint,
                              radius: 12,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Text(
                                context.l10n.quantity,
                                style: WaUi.bodyMedium.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                              const Spacer(),
                              _QtyCircle(
                                icon: Icons.remove,
                                onTap: _qty > 1
                                    ? () => setState(() => _qty--)
                                    : null,
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                child: AnimatedSwitcher(
                                  duration: AppMotion.content,
                                  child: Text(
                                    '$_qty',
                                    key: ValueKey(_qty),
                                    style: WaUi.bodyMedium.copyWith(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                              _QtyCircle(
                                icon: Icons.add,
                                onTap: _qty < 99
                                    ? () => setState(() => _qty++)
                                    : null,
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 28),
                        if (Constants.reviewsEnabled) _reviewsSection(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          _bottomBar(),
        ],
      ),
    );
  }

  Widget _businessCard() {
    final photo = widget.profile.profilePhotoUrl;
    final avg = widget.profile.avgRating > 0
        ? widget.profile.avgRating
        : _explore.avgRating;
    final count = widget.profile.reviewCount > 0
        ? widget.profile.reviewCount
        : _explore.reviewCount;

    return InkWell(
      onTap: _openBusiness,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: WaUi.searchBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: WaUi.divider),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: Colors.white,
              backgroundImage: BarqodyProfilePhoto.canDraw(photo)
                  ? NetworkImage(photo!)
                  : null,
              child: !BarqodyProfilePhoto.canDraw(photo)
                  ? Text(
                      _businessName.isNotEmpty
                          ? _businessName[0].toUpperCase()
                          : 'B',
                      style: WaUi.bodyMedium.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _businessName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: WaUi.bodyMedium.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (widget.profile.businessCategory != null &&
                      widget.profile.businessCategory!.trim().isNotEmpty)
                    Text(
                      widget.profile.businessCategory!,
                      style: WaUi.label.copyWith(color: WaUi.secondaryText),
                    ),
                  const SizedBox(height: 4),
                  if (Constants.reviewsEnabled)
                    Row(
                      children: [
                        if (avg > 0) ...[
                          const Icon(
                            Icons.star_rounded,
                            size: 15,
                            color: Color(0xFFF5A623),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${avg.toStringAsFixed(1)}${count > 0 ? ' ($count)' : ''}',
                            style: WaUi.label.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ] else
                          Text(
                            'No ratings yet',
                            style: WaUi.label.copyWith(
                              color: WaUi.secondaryText,
                            ),
                          ),
                      ],
                    ),
                  if (_address.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      _address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: WaUi.label.copyWith(color: WaUi.secondaryText),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: WaUi.secondaryText),
          ],
        ),
      ),
    );
  }

  Widget _metaChips() {
    final chips = <Widget>[];
    final itemRating = _explore.avgRating;
    final itemCount = _explore.reviewCount;
    if (Constants.reviewsEnabled && itemRating > 0 && itemCount > 0) {
      chips.add(
        _chip(
          '${itemRating.toStringAsFixed(1)} ($itemCount)',
          icon: Icons.star_rounded,
          iconColor: const Color(0xFFF5A623),
        ),
      );
    }
    if (_explore.distanceKm != null) {
      chips.add(
        _chip(
          '${_explore.distanceKm!.toStringAsFixed(1)} km',
          icon: Icons.near_me_outlined,
        ),
      );
    }
    if (_item.category.isNotEmpty) {
      chips.add(_chip(_item.category, icon: Icons.label_outline));
    }
    if (chips.isEmpty) return const SizedBox.shrink();
    return Wrap(spacing: 8, runSpacing: 8, children: chips);
  }

  Widget _reviewsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Reviews',
              style: WaUi.bodyMedium.copyWith(
                fontWeight: FontWeight.w800,
                fontSize: 17,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: _writeReview,
              child: const Text('Write a review'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_loadingReviews)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          )
        else if (_reviewsError != null)
          Text(
            _reviewsError!,
            style: WaUi.label.copyWith(color: Colors.redAccent),
          )
        else if (_reviews.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: WaUi.searchBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'No reviews for this ${_isService ? 'service' : 'item'} yet.',
              style: WaUi.body.copyWith(color: WaUi.secondaryText),
            ),
          )
        else
          ..._reviews.map(_reviewTile),
      ],
    );
  }

  Widget _reviewTile(BusinessReview review) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: WaUi.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: WaUi.searchBg,
                backgroundImage: review.reviewerPhoto != null &&
                        review.reviewerPhoto!.isNotEmpty
                    ? NetworkImage(review.reviewerPhoto!)
                    : null,
                child: review.reviewerPhoto == null ||
                        review.reviewerPhoto!.isEmpty
                    ? Text(
                        review.reviewerName.isNotEmpty
                            ? review.reviewerName[0].toUpperCase()
                            : 'U',
                      )
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  review.reviewerName.isNotEmpty
                      ? review.reviewerName
                      : 'Customer',
                  style: WaUi.bodyMedium.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Row(
                children: List.generate(5, (i) {
                  return Icon(
                    i < review.rating
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    size: 14,
                    color: const Color(0xFFF5A623),
                  );
                }),
              ),
            ],
          ),
          if (review.text.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(review.text, style: WaUi.body),
          ],
        ],
      ),
    );
  }

  Widget _bottomBar() {
    final unit = _unitPrice;
    final total = unit * (_isService ? 1 : _qty);
    final hasPrice = unit > 0;
    final money = hasPrice
        ? formatMoney(total, currency: _currency)
        : null;
    final needsCustomize = _item.activeOptionGroups.isNotEmpty;
    final action = _isStay
        ? (hasPrice
            ? 'Choose dates (${formatMoney(unit, currency: _currency)} / night)'
            : 'Choose dates')
        : _isService
        ? (hasPrice ? 'Book now ($money)' : 'Book now')
        : (needsCustomize
            ? (hasPrice ? 'Customize · $money' : 'Customize')
            : (hasPrice
                ? '${context.l10n.addToCart} ($money)'
                : context.l10n.addToCart));

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFEEF0F2))),
        ),
        child: AnimatedSwitcher(
          duration: AppMotion.content,
          switchInCurve: AppMotion.easeOut,
          switchOutCurve: AppMotion.easeIn,
          child: WaPrimaryButton(
            key: ValueKey(action),
            label: action,
            onPressed: _onPrimaryAction,
          ),
        ),
      ),
    );
  }

  Widget _chip(
    String label, {
    IconData? icon,
    Color iconColor = WaUi.secondaryText,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: WaUi.searchBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: iconColor),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: WaUi.label.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _heroFallback() {
    return Container(
      color: WaUi.searchBg,
      child: Icon(
        _isStay
            ? Icons.hotel_outlined
            : (_isService
                ? Icons.handyman_outlined
                : Icons.fastfood_outlined),
        size: 64,
        color: WaUi.secondaryText,
      ),
    );
  }
}

class _QtyCircle extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _QtyCircle({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: BarqodyChrome.fieldFill,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            icon,
            size: 18,
            color: onTap == null ? Colors.black26 : Colors.black,
          ),
        ),
      ),
    );
  }
}
