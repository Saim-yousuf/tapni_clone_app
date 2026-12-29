import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/l10n/draw_localizations_ext.dart';
import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/models/explore_business.dart';
import 'package:tapni_app/repository/draw_repo.dart';
import 'package:tapni_app/screens/draws/explore_draws_see_all_screen.dart';
import 'package:tapni_app/screens/draws/user_draw_detail_screen.dart';
import 'package:tapni_app/widgets/draw_cards.dart';
import 'package:tapni_app/models/explore_filters.dart';
import 'package:tapni_app/models/reward.dart';
import 'package:tapni_app/providers/connectivity_provider.dart';
import 'package:tapni_app/providers/explore_cart_provider.dart';
import 'package:tapni_app/providers/profile_provider.dart';
import 'package:tapni_app/repository/explore_repo.dart';
import 'package:tapni_app/repository/reward_repo.dart';
import 'package:tapni_app/screens/loyalty_program/customer/business_rewards_screen.dart';
import 'package:tapni_app/screens/explore_cart_screen.dart';
import 'package:tapni_app/screens/explore_search_screen.dart';
import 'package:tapni_app/screens/explore_see_all_screen.dart';
import 'package:tapni_app/screens/orders/orders_list_screen.dart';
import 'package:tapni_app/utils/api_error_messages.dart';
import 'package:tapni_app/utils/api_handler.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/business_categories.dart';
import 'package:tapni_app/utils/explore_actions.dart';
import 'package:tapni_app/utils/explore_location.dart';
import 'package:tapni_app/utils/location_helper.dart';
import 'package:tapni_app/utils/money_format.dart';
import 'package:tapni_app/utils/release_features.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/widgets/connection_error_state.dart';
import 'package:tapni_app/widgets/curved_bottom_nav.dart';
import 'package:tapni_app/widgets/explore_cards.dart';
import 'package:tapni_app/widgets/explore_home_widgets.dart';
import 'package:tapni_app/widgets/explore_location_sheet.dart';
import 'package:tapni_app/widgets/notification_icon_button.dart';
import 'package:tapni_app/widgets/pro_upgrade_sheet.dart';
import 'package:tapni_app/widgets/profile_screen_shimmer.dart';
import 'package:tapni_app/widgets/stamp_card.dart';
import 'package:tapni_app/widgets/wa_tools_widgets.dart';
import 'package:url_launcher/url_launcher.dart';

class ExploreScreen extends StatefulWidget {
  final bool isTab;
  final bool isActive;

  const ExploreScreen({super.key, this.isTab = false, this.isActive = true});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _repo = ExploreRepo();
  final _drawRepo = DrawRepo();
  final _scrollController = ScrollController();
  bool _collapsed = false;

  List<ExploreBusiness> _businesses = [];
  List<ExploreOffer> _offers = [];
  Map<String, int> _myStamps = {};
  List<ExploreItem> _items = [];
  List<ExploreItem> _deals = [];
  List<ExploreCoupon> _coupons = [];
  List<ExploreBanner> _banners = [];
  List<ExploreCategoryItem> _categories = [];
  List<ExploreDrawCard> _draws = [];
  String? _drawsLoadError;
  bool _started = false;
  bool _loading = true;
  String? _error;
  ExploreLocation? _location;
  bool _widened = false;
  int _requestId = 0;
  bool _businessPromoDismissed = false;
  int _lastReconnectTick = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    if (widget.isActive) _start();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final offset = _scrollController.offset;
    final collapsed = _collapsed ? offset > 8 : offset > 96;
    if (collapsed != _collapsed) setState(() => _collapsed = collapsed);
  }

  @override
  void didUpdateWidget(covariant ExploreScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive) _start();
  }

  void _start() {
    if (_started) return;
    _started = true;
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final saved = await ExploreLocation.load();
    var location = saved;
    if (saved == null || saved.isCurrent) {
      final allowed = await LocationHelper.ensurePermission(openSettings: true);
      final loc = allowed
          ? await LocationHelper.getCurrentLocation(openSettings: false)
          : null;
      if (loc != null) {
        final city = await ExploreGeocoder.cityAt(loc.latitude, loc.longitude);
        location = ExploreLocation(
          label: city ?? 'Near you',
          latitude: loc.latitude,
          longitude: loc.longitude,
          isCurrent: true,
          radiusKm: saved?.radiusKm ?? 25,
        );
        await location.save();
      }
    }
    if (!mounted) return;
    _location = location;
    await _load();
  }

  Future<ApiResponse> _nearby(double radiusKm) => _repo.getNearby(
    lat: _location?.latitude,
    lng: _location?.longitude,
    radiusKm: radiusKm,
  );

  Future<void> _load({bool reset = false}) async {
    final requestId = ++_requestId;
    if (reset || _error != null) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    final radius = (_location?.radiusKm ?? 25).toDouble();
    final results = await Future.wait([
      _nearby(radius),
      _repo.getBanners(),
      _repo.getCategories(),
    ]);
    if (!mounted || requestId != _requestId) return;

    var res = results[0];
    var widened = false;
    if (res.success &&
        _location != null &&
        radius < 100 &&
        _repo.parseNearby(res.data).businesses.isEmpty) {
      final wider = await _nearby(100);
      if (!mounted || requestId != _requestId) return;
      if (wider.success &&
          _repo.parseNearby(wider.data).businesses.isNotEmpty) {
        res = wider;
        widened = true;
      }
    }

    if (!res.success) {
      final message = ApiErrorMessages.sanitize(
        res.message,
        fallback: context.l10n.somethingWentWrong,
      );
      if (_loading) {
        setState(() {
          _loading = false;
          _error = message;
        });
      } else {
        showAppToast(
          context,
          message,
          kind: AppToastKind.warning,
          margin: EdgeInsets.fromLTRB(16, 0, 16, _bottomSpace(context)),
        );
      }
      return;
    }

    final parsed = _repo.parseNearby(res.data);
    if (parsed.offers.isNotEmpty) unawaited(_loadMyStamps());
    final nearby = await _drawRepo.fetchNearbyDraws(
      lat: _location?.latitude,
      lng: _location?.longitude,
      radiusKm: (_location?.radiusKm ?? 25).toDouble(),
    );
    if (!mounted || requestId != _requestId) return;
    setState(() {
      _loading = false;
      _widened = widened;
      _businesses = parsed.businesses;
      _offers = parsed.offers;
      _draws = nearby.draws;
      _drawsLoadError = nearby.error;
      _items = parsed.items;
      _deals = parsed.deals;
      _coupons = parsed.coupons;
      if (results[1].success) {
        _banners = _repo
            .parseBanners(results[1].data)
            .where((b) => b.isLive)
            .toList();
      }
      if (results[2].success) {
        _categories = _repo.parseCategories(results[2].data);
      }
    });
  }

  Future<void> _loadMyStamps() async {
    final res = await RewardRepo().getMyEnrollments();
    if (!mounted || !res.success) return;
    final data = res.data;
    final list = data is List
        ? data
        : (data is Map ? data['data'] as List? ?? const [] : const []);
    setState(() {
      _myStamps = {
        for (final raw in list.whereType<Map<String, dynamic>>())
          RewardEnrollment.fromJson(raw).programId:
              RewardEnrollment.fromJson(raw).stamps,
      };
    });
  }

  Future<void> _openStampCard(ExploreOffer offer) async {
    final rewards = await RewardRepo().getBusinessRewards(offer.businessId);
    if (!mounted) return;
    if (rewards.isEmpty) {
      await ExploreActions.openOffer(context, offer);
    } else {
      await Navigator.of(context).push(
        AppPageRoute(
          builder: (_) => BusinessRewardsScreen(
            businessId: offer.businessId,
            businessName: offer.businessName,
          ),
        ),
      );
    }
    if (mounted) await _loadMyStamps();
  }

  double _bottomSpace(BuildContext context) {
    if (!widget.isTab) return 24 + MediaQuery.paddingOf(context).bottom;
    return CurvedBottomNav.contentClearance(context) +
        CurvedBottomNav.fabOverhang() +
        16;
  }

  Future<void> _changeLocation() async {
    final next = await showExploreLocationSheet(context, current: _location);
    if (next == null || !mounted) return;
    await next.save();
    if (!mounted) return;
    setState(() => _location = next);
    await _load(reset: true);
  }

  void _handleBannerTap(ExploreBanner banner) {
    switch (banner.actionType) {
      case 'become_business':
        SubcriptionSheet.show(context);
        break;
      case 'offers':
        _openOffers();
        break;
      case 'page_products':
        _openSearch(section: ExploreSection.products);
        break;
      case 'page_services':
        _openSearch(section: ExploreSection.services);
        break;
      case 'page_businesses':
        _openSearch(section: ExploreSection.shops);
        break;
      case 'business':
        final username = banner.actionUrl.trim().replaceFirst(
          RegExp(r'^@'),
          '',
        );
        openExploreBusiness(context, username);
        break;
      case 'url':
        _openBannerUrl(banner.actionUrl);
        break;
    }
  }

  Future<void> _openBannerUrl(String raw) async {
    var url = raw.trim();
    if (url.isEmpty) return;
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://$url';
    }
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _openSearch({
    ExploreSection section = ExploreSection.all,
    ExploreFilters filters = const ExploreFilters(),
    bool autofocus = false,
  }) async {
    await Navigator.of(context).push(
      AppPageRoute(
        builder: (_) => ExploreSearchScreen(
          categories: _orderedCategories,
          location: _location,
          initialSection: section,
          filters: filters,
          autofocus: autofocus,
        ),
      ),
    );
    if (!mounted) return;
    final saved = await ExploreLocation.load();
    if (!mounted || saved == null) return;
    if (saved.latitude != _location?.latitude ||
        saved.longitude != _location?.longitude ||
        saved.radiusKm != _location?.radiusKm) {
      _location = saved;
      await _load(reset: true);
    }
  }

  void _openOffers() {
    if (_offers.isEmpty) {
      _openSearch(filters: const ExploreFilters(dealsOnly: true));
      return;
    }
    Navigator.of(context).push(
      AppPageRoute(
        builder: (_) => ExploreSeeAllScreen(
          kind: ExploreSeeAllKind.offers,
          offers: _offers,
        ),
      ),
    );
  }

  void _openCart() {
    if (context.read<ExploreCartProvider>().isEmpty) {
      showAppToast(
        context,
        'Your cart is empty',
        kind: AppToastKind.warning,
        duration: const Duration(seconds: 2),
        margin: EdgeInsets.fromLTRB(16, 0, 16, _bottomSpace(context)),
      );
      return;
    }
    Navigator.of(
      context,
    ).push(AppPageRoute(builder: (_) => const ExploreCartScreen()));
  }

  void _openOrders() {
    Navigator.of(context).push(
      AppPageRoute(
        builder: (_) => const OrdersListScreen(isBusinessView: false),
      ),
    );
  }

  List<ExploreCategoryItem> get _orderedCategories {
    final categories = _categories.isNotEmpty
        ? _categories
        : [
            for (final name in kBusinessCategories)
              ExploreCategoryItem(id: name, name: name, label: name),
          ];
    final nearby = _businesses.map((b) => b.businessCategory).toSet();
    return [
      ...categories.where((c) => nearby.contains(c.name)),
      ...categories.where((c) => !nearby.contains(c.name)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final reconnectTick = context.select<ConnectivityProvider, int>(
      (c) => c.reconnectTick,
    );
    if (reconnectTick != _lastReconnectTick) {
      _lastReconnectTick = reconnectTick;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _started) unawaited(_load());
      });
    }

    final palette = ExplorePalette.of(context);
    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              alignment: Alignment.topCenter,
              child: _collapsed
                  ? const SizedBox(width: double.infinity)
                  : _header(palette),
            ),
            _searchBar(palette),
            Expanded(
              child: RefreshIndicator(
                color: palette.text,
                onRefresh: _load,
                child: _buildBody(palette),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(ExplorePalette palette) {
    final location = _location;
    final canSeeOrders =
        ReleaseFeatures.canUseShopping || ReleaseFeatures.canOpenPublicWebsite;
    final canGoBack = !widget.isTab && Navigator.of(context).canPop();
    return Padding(
      padding: EdgeInsets.fromLTRB(canGoBack ? 4 : 18, 10, 18, 0),
      child: Row(
        children: [
          if (canGoBack)
            IconButton(
              icon: Icon(Icons.arrow_back_rounded, color: palette.text),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          Expanded(
            child: InkWell(
              onTap: _changeLocation,
              borderRadius: BorderRadius.circular(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Near you',
                    style: TextStyle(color: palette.muted, fontSize: 11),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        size: 17,
                        color: palette.text,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          location == null
                              ? 'Set your location'
                              : isolateText(location.label),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: palette.text,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 20,
                        color: palette.text,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (canSeeOrders) ...[
            const SizedBox(width: 8),
            ExploreCircleButton(
              tooltip: 'My Orders & Bookings',
              onPressed: _openOrders,
              child: Icon(
                Icons.receipt_long_outlined,
                size: 20,
                color: palette.text,
              ),
            ),
          ],
          const SizedBox(width: 8),
          _cartButton(palette),
          const SizedBox(width: 8),
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: palette.fill,
              shape: BoxShape.circle,
            ),
            child: NotificationIconButton(iconSize: 21),
          ),
        ],
      ),
    );
  }

  Widget _cartButton(ExplorePalette palette) {
    return ExploreCircleButton(
      tooltip: 'Cart',
      onPressed: _openCart,
      child: Consumer<ExploreCartProvider>(
        builder: (context, cart, _) => Badge(
          isLabelVisible: cart.hasItems,
          backgroundColor: palette.text,
          textColor: palette.inverse,
          label: Text('${cart.itemCount}'),
          child: Icon(
            Icons.shopping_bag_outlined,
            size: 20,
            color: palette.text,
          ),
        ),
      ),
    );
  }

  Widget _searchBar(ExplorePalette palette) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 6),
      child: Row(
        children: [
          Expanded(
            child: Material(
              color: palette.fill,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _openSearch(autofocus: true),
                child: SizedBox(
                  height: 44,
                  child: Row(
                    children: [
                      const SizedBox(width: 16),
                      Icon(Icons.search, size: 20, color: palette.muted),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Burger, salon, room...',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: palette.muted, fontSize: 13),
                        ),
                      ),
                      Material(
                        color: palette.text,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _openSearch(),
                          child: SizedBox(
                            width: 32,
                            height: 32,
                            child: Icon(
                              Icons.tune_rounded,
                              size: 17,
                              color: palette.inverse,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_collapsed) ...[const SizedBox(width: 10), _cartButton(palette)],
        ],
      ),
    );
  }

  ExploreSlide _bannerSlide(ExploreBanner banner) => ExploreSlide(
    title: banner.title,
    subtitle: banner.subtitle,
    button: banner.buttonText,
    image: banner.image,
    isAd: banner.source != 'admin',
    onTap: () => _handleBannerTap(banner),
  );

  List<ExploreSlide> get _heroSlides {
    if (_banners.isNotEmpty) {
      final main = _banners.length > 1
          ? _banners.sublist(0, _banners.length - 1)
          : _banners;
      return main.take(5).map(_bannerSlide).toList();
    }
    final shown = <String>{};
    return [
      for (final item in _deals)
        if ((item.image ?? '').isNotEmpty && shown.add(item.businessId))
          ExploreSlide(
            title: '${item.discountPercent}% off ${item.name}',
            subtitle:
                '${item.businessName} · ${formatMoney(item.price, currency: item.currency)}',
            button: item.section == 'food' || item.section == 'products'
                ? 'Order now'
                : 'Book now',
            image: item.image!,
            onTap: () => ExploreActions.openCatalogItem(context, item),
          ),
    ].take(3).toList();
  }

  Widget _buildBody(ExplorePalette palette) {
    if (_loading) return const _ExploreSkeleton();

    if (_error != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20, 56, 20, _bottomSpace(context)),
        children: [ConnectionErrorState(message: _error!, onRetry: _load)],
      );
    }

    final isPro = context.select<ProfileProvider, bool>((p) => p.profile.isPro);
    final slides = _heroSlides;
    final coupons = <String, ExploreCoupon>{};
    for (final coupon in _coupons) {
      coupons.putIfAbsent(coupon.businessUsername, () => coupon);
    }
    List<ExploreItem> of(ExploreSection section) =>
        _items.where((i) => i.section == section.apiType).toList();
    final stays = of(ExploreSection.stays);
    final withStamps = {for (final o in _offers) o.businessUsername};

    return ListView(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(top: 8, bottom: _bottomSpace(context)),
      children: [
        if (_location == null) _locationPrompt(palette),
        if (_widened) _widenedNote(palette),
        ExploreShortcutRow(
          shortcuts: [
            for (final (section, icon) in const [
              (ExploreSection.food, Icons.restaurant_outlined),
              (ExploreSection.products, Icons.shopping_bag_outlined),
              (ExploreSection.services, Icons.design_services_outlined),
              (ExploreSection.stays, Icons.hotel_outlined),
            ])
              ExploreShortcut(
                section.label,
                icon,
                () => _openSearch(section: section),
              ),
          ],
        ),
        if (slides.isNotEmpty) ...[
          const SizedBox(height: 10),
          ExploreHeroCarousel(slides: slides),
        ],
        if (_businesses.isEmpty)
          _emptyArea(palette)
        else ...[
          _sectionHeader(
            palette,
            _location == null ? 'Shops' : 'Shops near you',
            onSeeAll: () => _openSearch(section: ExploreSection.shops),
          ),
          _rail([
            for (final biz in _businesses.take(10))
              ExploreShopCard(
                business: biz,
                coupon: coupons[biz.username],
                hasStampCard: withStamps.contains(biz.username),
              ),
          ]),
          _sectionHeader(
            palette,
            context.l10n.drawsNearYouTitle,
            onSeeAll: _draws.isEmpty
                ? null
                : () {
                    Navigator.of(context).push(
                      AppPageRoute(
                        builder: (_) => ExploreDrawsSeeAllScreen(
                          draws: _draws,
                          location: _location,
                        ),
                      ),
                    );
                  },
          ),
          if (_drawsLoadError != null && _draws.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                _drawsLoadError!,
                style: TextStyle(color: palette.muted),
              ),
            )
          else if (_draws.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: palette.border),
                ),
                child: Text(
                  context.l10n.drawsExploreEmpty,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: palette.muted),
                ),
              ),
            )
          else
            _rail([
              for (final d in _draws.take(8))
                DrawNearYouCard(
                  draw: d,
                  onTap: () {
                    Navigator.of(context).push(
                      AppPageRoute(
                        builder: (_) => UserDrawDetailScreen(drawId: d.id),
                      ),
                    );
                  },
                ),
            ]),
          if (_offers.isNotEmpty) ...[
            _sectionHeader(palette, 'Stamp cards', onSeeAll: _openOffers),
            _rail([
              for (final offer in _offers.take(8))
                StampCard(
                  width: 280,
                  title: offer.title,
                  businessName: offer.businessName,
                  photo: offer.businessPhoto,
                  rule: offer.earnRule,
                  reward: offer.rewardName,
                  total: offer.stamps,
                  done: _myStamps[offer.id] ?? 0,
                  onTap: () => _openStampCard(offer),
                ),
            ]),
          ],
          ..._itemSection(
            palette,
            'Deals for you',
            _deals,
            () => _openSearch(filters: const ExploreFilters(dealsOnly: true)),
          ),
          if (_banners.length > 1) ...[
            const SizedBox(height: 20),
            ExploreSlimBanner(slide: _bannerSlide(_banners.last)),
          ],
          ..._itemSection(
            palette,
            'Popular food',
            of(ExploreSection.food),
            () => _openSearch(section: ExploreSection.food),
          ),
          ..._itemSection(
            palette,
            'Products',
            of(ExploreSection.products),
            () => _openSearch(section: ExploreSection.products),
          ),
          ..._itemSection(
            palette,
            'Book a service',
            of(ExploreSection.services),
            () => _openSearch(section: ExploreSection.services),
          ),
          if (stays.isNotEmpty) ...[
            _sectionHeader(
              palette,
              'Places to stay',
              onSeeAll: () => _openSearch(section: ExploreSection.stays),
            ),
            for (final item in stays.take(3)) ExploreStayCard(item: item),
          ],
        ],
        if (!isPro &&
            !_businessPromoDismissed &&
            ReleaseFeatures.canUseBusinessPro) ...[
          const SizedBox(height: 24),
          _businessPrompt(),
        ],
      ],
    );
  }

  Widget _locationPrompt(ExplorePalette palette) {
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 0, 18, 16),
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      decoration: palette.card(),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "See what's near you",
                  style: TextStyle(
                    color: palette.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Pick a city to see nearby places.',
                  style: TextStyle(color: palette.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _solidButton(palette, 'Choose', _changeLocation),
        ],
      ),
    );
  }

  Widget _widenedNote(ExplorePalette palette) {
    final radius = _location?.radiusKm ?? 25;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 16, color: palette.muted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Nothing within $radius km, showing results up to 100 km.',
              style: TextStyle(color: palette.muted, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _solidButton(
    ExplorePalette palette,
    String label,
    VoidCallback onPressed,
  ) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: palette.text,
        foregroundColor: palette.inverse,
        minimumSize: const Size(0, 40),
        shape: const StadiumBorder(),
      ),
      child: Text(label),
    );
  }

  Widget _sectionHeader(
    ExplorePalette palette,
    String title, {
    VoidCallback? onSeeAll,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 10, 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: palette.text,
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (onSeeAll != null)
            TextButton(
              onPressed: onSeeAll,
              style: TextButton.styleFrom(
                foregroundColor: palette.muted,
                minimumSize: const Size(0, 32),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('See all'),
                  Icon(Icons.chevron_right_rounded, size: 18),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _rail(List<Widget> children) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final child in children)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: child,
            ),
        ],
      ),
    );
  }

  List<Widget> _itemSection(
    ExplorePalette palette,
    String title,
    List<ExploreItem> items,
    VoidCallback onSeeAll,
  ) {
    if (items.isEmpty) return const [];
    return [
      _sectionHeader(palette, title, onSeeAll: onSeeAll),
      _rail([for (final item in items.take(8)) ExploreDealCard(item: item)]),
    ];
  }

  Widget _emptyArea(ExplorePalette palette) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 40, 32, 0),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: palette.fill,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.explore_outlined, size: 32, color: palette.muted),
          ),
          const SizedBox(height: 16),
          Text(
            'Nothing here yet',
            style: TextStyle(
              color: palette.text,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'No BarQody business is taking orders in this area yet.',
            textAlign: TextAlign.center,
            style: TextStyle(color: palette.muted, fontSize: 13),
          ),
          const SizedBox(height: 16),
          _solidButton(palette, 'Change location', _changeLocation),
        ],
      ),
    );
  }

  Widget _businessPrompt() {
    return WaForYouCard(
      title: 'Become a Business',
      description: 'Get found by customers near you.',
      buttonLabel: context.l10n.tryBusinessPro,
      onTap: () => SubcriptionSheet.show(context),
      onDismiss: () => setState(() => _businessPromoDismissed = true),
    );
  }
}

class _ExploreSkeleton extends StatelessWidget {
  const _ExploreSkeleton();

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (var i = 0; i < 4; i++)
                const ShimmerBox(width: 50, height: 50, borderRadius: 18),
            ],
          ),
          const SizedBox(height: 24),
          const ShimmerBox(
            width: double.infinity,
            height: 150,
            borderRadius: 22,
          ),
          const SizedBox(height: 28),
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: ShimmerBox(width: 140, height: 16, borderRadius: 6),
          ),
          const SizedBox(height: 14),
          const Row(
            children: [
              Expanded(
                child: ShimmerBox(
                  width: double.infinity,
                  height: 180,
                  borderRadius: 20,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: ShimmerBox(
                  width: double.infinity,
                  height: 180,
                  borderRadius: 20,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
