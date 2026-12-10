import 'package:tapni_app/utils/app_page_transitions.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/models/explore_business.dart';
import 'package:tapni_app/models/explore_filters.dart';
import 'package:tapni_app/utils/api_handler.dart';
import 'package:tapni_app/utils/explore_location.dart';
import 'package:tapni_app/widgets/explore_cards.dart';
import 'package:tapni_app/widgets/explore_location_sheet.dart';
import 'package:tapni_app/providers/explore_cart_provider.dart';
import 'package:tapni_app/providers/connectivity_provider.dart';
import 'package:tapni_app/providers/profile_provider.dart';
import 'package:tapni_app/repository/explore_repo.dart';
import 'package:tapni_app/screens/explore_cart_screen.dart';
import 'package:tapni_app/screens/explore_search_screen.dart';
import 'package:tapni_app/screens/explore_see_all_screen.dart';
import 'package:tapni_app/screens/notifications_screen.dart';
import 'package:tapni_app/screens/orders/orders_list_screen.dart';
import 'package:tapni_app/utils/api_error_messages.dart';
import 'package:tapni_app/utils/business_categories.dart';
import 'package:tapni_app/utils/explore_actions.dart';
import 'package:tapni_app/utils/location_helper.dart';
import 'package:tapni_app/utils/theme.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/widgets/cached_app_image.dart';
import 'package:tapni_app/widgets/connection_error_state.dart';
import 'package:tapni_app/widgets/profile_screen_shimmer.dart';
import 'package:tapni_app/widgets/pro_upgrade_sheet.dart';
import 'package:tapni_app/widgets/shop_product_card.dart';
import 'package:url_launcher/url_launcher.dart';

/// Theme-aware colors for explore screens (light + dark).
class _ExploreTheme {
  final Color scaffold;
  final Color surface;
  final Color primaryText;
  final Color secondaryText;
  final Color mutedText;
  final Color border;
  final Color searchFill;
  final Color chipUnselected;
  final Color chipBorder;
  final Color emptyIconBg;
  final Color locationIconBg;
  final Color locationIconBorder;
  final Color categoryTagBg;
  final Color categoryTagText;
  final Color imageFallbackStart;
  final Color imageFallbackEnd;
  final Color imageFallbackIcon;
  final Color shadow;
  final Color ratingBadgeBg;
  final Color accent;
  final Color onAccent;
  final Color sectionIconBg;
  final LinearGradient promoGradient;
  final Color promoTitleColor;
  final Color promoSubtitleColor;
  final Color promoButtonBg;
  final Color promoButtonText;

  const _ExploreTheme._({
    required this.scaffold,
    required this.surface,
    required this.primaryText,
    required this.secondaryText,
    required this.mutedText,
    required this.border,
    required this.searchFill,
    required this.chipUnselected,
    required this.chipBorder,
    required this.emptyIconBg,
    required this.locationIconBg,
    required this.locationIconBorder,
    required this.categoryTagBg,
    required this.categoryTagText,
    required this.imageFallbackStart,
    required this.imageFallbackEnd,
    required this.imageFallbackIcon,
    required this.shadow,
    required this.ratingBadgeBg,
    required this.accent,
    required this.onAccent,
    required this.sectionIconBg,
    required this.promoGradient,
    required this.promoTitleColor,
    required this.promoSubtitleColor,
    required this.promoButtonBg,
    required this.promoButtonText,
  });

  factory _ExploreTheme.of(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return _ExploreTheme._(
      scaffold: theme.scaffoldBackgroundColor,
      surface: isDark ? const Color(0xFF1A1A1A) : AppTheme.cardLightBg,
      primaryText: theme.colorScheme.onSurface,
      secondaryText:
          isDark ? const Color(0xFFB0B3B8) : WaUi.secondaryText,
      mutedText: isDark ? const Color(0xFF8A8D91) : const Color(0xFF94A3B8),
      border: isDark ? const Color(0xFF3A3B3C) : const Color(0xFFE2E8F0),
      searchFill: isDark ? const Color(0xFF3A3B3C) : const Color(0xFFF8FAFC),
      chipUnselected: isDark ? const Color(0xFF2A2B2C) : const Color(0xFFF0F2F5),
      chipBorder: isDark ? const Color(0xFF3A3B3C) : const Color(0xFFE9EDEF),
      emptyIconBg: isDark ? const Color(0xFF2A2B2C) : const Color(0xFFF5F6F8),
      locationIconBg: isDark ? const Color(0xFF2A2B2C) : const Color(0xFFF0F2F5),
      locationIconBorder:
          isDark ? const Color(0xFF3A3B3C) : const Color(0xFFE9EDEF),
      categoryTagBg: isDark ? const Color(0xFF2A2B2C) : const Color(0xFFF1F5F9),
      categoryTagText:
          isDark ? const Color(0xFFB0B3B8) : const Color(0xFF475569),
      imageFallbackStart:
          isDark ? const Color(0xFF2A2B2C) : const Color(0xFFF4F5F7),
      imageFallbackEnd:
          isDark ? const Color(0xFF1A1A1A) : const Color(0xFFE6E9ED),
      imageFallbackIcon:
          isDark ? const Color(0xFF8A8D91) : const Color(0xFF9AA3AB),
      shadow: isDark ? Colors.black54 : Colors.black,
      ratingBadgeBg: isDark ? const Color(0xFF2A2B2C) : Colors.white,
      accent: isDark ? AppTheme.secondaryWhite : AppTheme.primaryBlack,
      onAccent: isDark ? AppTheme.primaryBlack : AppTheme.secondaryWhite,
      sectionIconBg: isDark ? const Color(0xFF2A2B2C) : const Color(0xFFF0F2F5),
      promoGradient: isDark
          ? const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2A2B2C), Color(0xFF1A1A1A)],
            )
          : AppTheme.goldGradient,
      promoTitleColor: AppTheme.secondaryWhite,
      promoSubtitleColor:
          isDark ? const Color(0xFFB0B3B8) : const Color(0xCCFFFFFF),
      promoButtonBg: AppTheme.secondaryWhite,
      promoButtonText: AppTheme.primaryBlack,
    );
  }
}

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _repo = ExploreRepo();
  final _searchController = TextEditingController();
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  List<ExploreBusiness> _businesses = [];
  List<ExploreOffer> _offers = [];
  List<ExploreItem> _items = [];
  List<ExploreItem> _deals = [];
  List<ExploreCoupon> _coupons = [];
  List<ExploreBanner> _banners = [];
  List<ExploreCategoryItem> _categories = [];
  bool _loading = true;
  String? _error;
  ExploreLocation? _location;
  bool _widened = false;
  int _requestId = 0;
  bool _businessPromoDismissed = false;
  final _bannerController = PageController();
  int _bannerPage = 0;
  Timer? _bannerTimer;
  int _lastReconnectTick = 0;

  @override
  void initState() {
    super.initState();
    _bootstrap();
    _startBannerTimer();
  }

  void _startBannerTimer() {
    _bannerTimer?.cancel();
    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      final count = _banners.isEmpty ? 3 : _banners.length;
      if (count <= 1) return;
      final next = (_bannerPage + 1) % count;
      if (_bannerController.hasClients) {
        _bannerController.animateToPage(
          next,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
      setState(() => _bannerPage = next);
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final saved = await ExploreLocation.load();
    var location = saved;
    if (saved == null || saved.isCurrent) {
      final loc = await LocationHelper.getCurrentLocation(openSettings: false);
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

  Future<void> _load() async {
    final requestId = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
    });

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
      if (wider.success && _repo.parseNearby(wider.data).businesses.isNotEmpty) {
        res = wider;
        widened = true;
      }
    }

    if (!res.success) {
      setState(() {
        _loading = false;
        _error = ApiErrorMessages.sanitize(
          res.message,
          fallback: context.l10n.somethingWentWrong,
        );
      });
      return;
    }

    final parsed = _repo.parseNearby(res.data);
    setState(() {
      _loading = false;
      _widened = widened;
      _businesses = parsed.businesses;
      _offers = parsed.offers;
      _items = parsed.items;
      _deals = parsed.deals;
      _coupons = parsed.coupons;
      _banners = results[1].success ? _repo.parseBanners(results[1].data) : [];
      _categories =
          results[2].success ? _repo.parseCategories(results[2].data) : [];
      if (_bannerPage >= (_banners.isEmpty ? 3 : _banners.length)) {
        _bannerPage = 0;
      }
    });
  }

  Future<void> _changeLocation() async {
    final next = await showExploreLocationSheet(context, current: _location);
    if (next == null || !mounted) return;
    await next.save();
    if (!mounted) return;
    setState(() => _location = next);
    await _load();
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
        _openSearch(section: ExploreSection.products, autofocus: false);
        break;
      case 'page_services':
        _openSearch(section: ExploreSection.services, autofocus: false);
        break;
      case 'page_businesses':
        _openSearch(autofocus: false);
        break;
      case 'business':
        final username = banner.actionUrl.trim().replaceFirst(RegExp(r'^@'), '');
        if (username.isEmpty) return;
        openExploreBusiness(context, username);
        break;
      case 'url':
        _openBannerUrl(banner.actionUrl);
        break;
      default:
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
    ExploreSection section = ExploreSection.shops,
    ExploreFilters filters = const ExploreFilters(),
    bool autofocus = true,
  }) async {
    await Navigator.of(context).push(
      AppPageRoute(
        builder: (_) => ExploreSearchScreen(
          categories: _categories,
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
      await _load();
    }
  }

  void _openOffers() {
    if (_offers.isEmpty) {
      _openSearch(
        filters: const ExploreFilters(dealsOnly: true),
        autofocus: false,
      );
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

  void _openOffer(ExploreOffer offer) {
    ExploreActions.openOffer(context, offer);
  }

  @override
  Widget build(BuildContext context) {
    final reconnectTick = context.watch<ConnectivityProvider>().reconnectTick;
    if (reconnectTick != _lastReconnectTick) {
      _lastReconnectTick = reconnectTick;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_load());
      });
    }

    final colors = _ExploreTheme.of(context);
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: colors.scaffold,
      drawer: _ExploreDrawer(
        colors: colors,
        locationHint: _location?.label ?? 'Set your location',
        onChangeLocation: () {
          Navigator.of(context).pop();
          _changeLocation();
        },
        onSearch: () {
          Navigator.of(context).pop();
          _openSearch(autofocus: true);
        },
        onCart: () {
          Navigator.of(context).pop();
          _openCart();
        },
        onOrders: () {
          Navigator.of(context).pop();
          Navigator.of(context).push(
            AppPageRoute(
              builder: (_) => const OrdersListScreen(isBusinessView: false),
            ),
          );
        },
        onNotifications: () {
          Navigator.of(context).pop();
          Navigator.of(context).push(
            AppPageRoute(builder: (_) => const NotificationsScreen()),
          );
        },
        onBecomeBusiness: () {
          Navigator.of(context).pop();
          SubcriptionSheet.show(context);
        },
        onRewardOffers: () {
          Navigator.of(context).pop();
          _openOffers();
        },
      ),
      body: RefreshIndicator(
        color: colors.accent,
        onRefresh: _load,
        edgeOffset: MediaQuery.paddingOf(context).top + 40,
        notificationPredicate: (notification) =>
            notification.depth == 0 || notification.depth == 1,
        child: _buildBody(colors),
      ),
    );
  }

  void _openCart() {
    final cart = context.read<ExploreCartProvider>();
    if (cart.isEmpty) {
      showAppToast(
        context,
        'Your cart is empty',
        kind: AppToastKind.warning,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      );
      return;
    }
    Navigator.of(context).push(
      AppPageRoute(builder: (_) => const ExploreCartScreen()),
    );
  }

  Widget _heroTopBar(_ExploreTheme colors) {
    final top = MediaQuery.paddingOf(context).top;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, top + 6, 12, 0),
      child: Row(
        children: [
          if (Navigator.of(context).canPop()) ...[
            Material(
              color: Colors.white,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Navigator.of(context).maybePop(),
                child: const SizedBox(
                  width: 38,
                  height: 38,
                  child: Icon(
                    Icons.arrow_back_rounded,
                    size: 20,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
          GestureDetector(
            onTap: () => _scaffoldKey.currentState?.openDrawer(),
            child: Row(
              children: [
                Image.asset(
                  'assets/images/png/app_icon.png',
                  width: 26,
                  height: 26,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.auto_awesome,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'BARQODY',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          Material(
            color: Colors.white,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: _openCart,
              child: SizedBox(
                width: 38,
                height: 38,
                child: Consumer<ExploreCartProvider>(
                  builder: (context, cart, _) {
                    return Badge(
                      isLabelVisible: cart.hasItems,
                      backgroundColor: Colors.black,
                      label: Text(
                        '${cart.itemCount}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                      ),
                      child: const Icon(
                        Icons.shopping_bag_outlined,
                        size: 18,
                        color: Colors.black,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: Colors.white,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                Navigator.of(context).push(
                  AppPageRoute(
                    builder: (_) => const NotificationsScreen(),
                  ),
                );
              },
              child: const SizedBox(
                width: 38,
                height: 38,
                child: Icon(
                  Icons.notifications_none_rounded,
                  size: 20,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchBarField({bool pinned = false}) {
    return GestureDetector(
      onTap: () => _openSearch(autofocus: true),
      child: Container(
        height: 48,
        padding: const EdgeInsets.fromLTRB(14, 0, 6, 0),
        decoration: BoxDecoration(
          color: const Color(0xFFF2F2F7),
          borderRadius: BorderRadius.circular(24),
          // No stroke when pinned — avoids the “border floating over banner” look.
          border: pinned
              ? null
              : Border.all(color: const Color(0xFFE8E8ED)),
        ),
        child: Row(
          children: [
            const Icon(Icons.search, color: Color(0xFF8E8E93), size: 20),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Search shops, food, services…',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Color(0xFF8E8E93),
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            Material(
              color: Colors.black,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => _openSearch(autofocus: false),
                child: const SizedBox(
                  width: 34,
                  height: 34,
                  child: Icon(
                    Icons.tune_rounded,
                    color: Colors.white,
                    size: 17,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(_ExploreTheme colors) {
    if (_loading) {
      return _ExploreSkeleton(colors: colors);
    }

    if (_error != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          SizedBox(height: MediaQuery.paddingOf(context).top + 80),
          ConnectionErrorState(
            message: _error!,
            onRetry: _load,
          ),
        ],
      );
    }

    final offers = _offers;
    final isPro = context.watch<ProfileProvider>().profile.isPro;
    final isEmpty = _businesses.isEmpty;

    final topPad = MediaQuery.paddingOf(context).top;
    // Banner + compact search sheet (overlap painted upward separately).
    const sheetSearchBlock = 72.0;
    const toolbarH = 64.0;
    final expandedHeight = topPad + 250 + sheetSearchBlock;
    // Pin only once the app bar is fully collapsed — avoids search floating over banner.
    final pinAfter = expandedHeight - toolbarH - 2;

    return NestedScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      headerSliverBuilder: (context, innerBoxIsScrolled) {
        return [
          SliverLayoutBuilder(
            builder: (context, constraints) {
              final pinSearch = constraints.scrollOffset >= pinAfter;
              return SliverAppBar(
                pinned: true,
                floating: false,
                stretch: true,
                elevation: 0,
                scrolledUnderElevation: 0,
                forceElevated: false,
                backgroundColor:
                    pinSearch ? colors.scaffold : Colors.transparent,
                surfaceTintColor: Colors.transparent,
                shadowColor: Colors.transparent,
                automaticallyImplyLeading: false,
                leading: const SizedBox.shrink(),
                leadingWidth: 0,
                centerTitle: true,
                titleSpacing: 16,
                // Same Bayut pattern: search appears in `title` only after full collapse.
                toolbarHeight: pinSearch ? toolbarH : 0.01,
                expandedHeight: expandedHeight,
                title: pinSearch
                    ? Padding(
                        padding: const EdgeInsets.only(left: 4, right: 4),
                        child: _searchBarField(pinned: true),
                      )
                    : const SizedBox.shrink(),
                flexibleSpace: FlexibleSpaceBar(
                  collapseMode: CollapseMode.pin,
                  stretchModes: const [
                    StretchMode.zoomBackground,
                  ],
                  background: pinSearch
                      ? ColoredBox(color: colors.scaffold)
                      : Stack(
                          fit: StackFit.expand,
                          clipBehavior: Clip.hardEdge,
                          children: [
                            // Banner tucked under the sheet so rounded corners stay opaque.
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              bottom: sheetSearchBlock - 36,
                              child: _ExploreBannerCarousel(
                                controller: _bannerController,
                                currentPage: _bannerPage,
                                banners: _banners,
                                onPageChanged: (index) =>
                                    setState(() => _bannerPage = index),
                                colors: colors,
                                onBannerTap: _handleBannerTap,
                                onBecomeBusiness: () =>
                                    SubcriptionSheet.show(context),
                                onExploreOffers: _openOffers,
                                fullBleed: true,
                                fillParent: true,
                              ),
                            ),
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              child: _heroTopBar(colors),
                            ),
                            // Compact sheet — tight top gap; extra fill extends under banner.
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Positioned(
                                    left: 0,
                                    right: 0,
                                    top: -18,
                                    bottom: 0,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: colors.scaffold,
                                        borderRadius:
                                            const BorderRadius.vertical(
                                          top: Radius.circular(28),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      20,
                                      5,
                                      20,
                                      12,
                                    ),
                                    child: _searchBarField(),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                ),
              );
            },
          ),
        ];
      },
      body: ColoredBox(
        color: colors.scaffold,
        child: ListView(
          padding: EdgeInsets.zero,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          children: [
              _locationBar(colors),
              _ExploreCategoryIconGrid(
                categories: _categories,
                selectedCategory: null,
                colors: colors,
                onSelect: (category) {
                  if (category == null || category.isEmpty) return;
                  _openSearch(
                    filters: ExploreFilters(industry: category),
                    autofocus: false,
                  );
                },
              ),
              const SizedBox(height: 14),
              _sectionShortcuts(colors),
              if (isEmpty)
                _emptyArea(colors)
              else ...[
                if (_deals.isNotEmpty || _coupons.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  _sectionHeader(
                    title: 'Offers & discounts',
                    colors: colors,
                    onViewAll: () => _openSearch(
                      filters: const ExploreFilters(dealsOnly: true),
                      autofocus: false,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final coupon in _coupons.take(4))
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: ExploreCouponCard(coupon: coupon),
                    ),
                  if (_deals.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ExploreItemWrap(items: _deals.take(4).toList()),
                    ),
                ],
                if (offers.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  _sectionHeader(
                    title: 'Reward cards',
                    colors: colors,
                    onViewAll: _openOffers,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: _FigmaOfferCard.listHeight,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                      itemCount: offers.length.clamp(0, 8),
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final offer = offers[index];
                        return _FigmaOfferCard(
                          title: offer.title,
                          brand: offer.businessName,
                          imageUrl: offer.businessPhoto ?? offer.logo,
                          onTap: () => _openOffer(offer),
                          onAdd: () => _openOffer(offer),
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                _sectionHeader(
                  title: 'Shops near you',
                  colors: colors,
                  onViewAll: () => _openSearch(autofocus: false),
                ),
                const SizedBox(height: 12),
                for (final biz in _businesses.take(5))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: ExploreBusinessTile(business: biz),
                  ),
                ..._itemSection(colors, ExploreSection.food, 'Food'),
                ..._itemSection(colors, ExploreSection.products, 'Products'),
                ..._itemSection(colors, ExploreSection.services, 'Services'),
                ..._itemSection(colors, ExploreSection.stays, 'Places to stay'),
              ],
              if (!isPro && !_businessPromoDismissed)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: _ExplorePromoBanner(
                    colors: colors,
                    onTap: () => SubcriptionSheet.show(context),
                    onDismiss: () =>
                        setState(() => _businessPromoDismissed = true),
                  ),
                ),
              const SizedBox(height: 122),
            ],
          ),
        ),
    );
  }

  Widget _locationBar(_ExploreTheme colors) {
    final location = _location;
    final radius = location?.radiusKm ?? 25;
    final hintStyle = TextStyle(color: colors.secondaryText, fontSize: 12);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: _changeLocation,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Icon(
                    Icons.location_on_rounded,
                    size: 18,
                    color: colors.primaryText,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      location == null
                          ? 'Set your location'
                          : '${location.label} · $radius km',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.primaryText,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: colors.primaryText,
                  ),
                ],
              ),
            ),
          ),
          if (location == null)
            Text(
              'Showing everything. Pick a city to see what is nearby.',
              style: hintStyle,
            )
          else if (_widened)
            Text(
              'Nothing within $radius km, showing results up to 100 km.',
              style: hintStyle,
            ),
        ],
      ),
    );
  }

  Widget _sectionShortcuts(_ExploreTheme colors) {
    const sections = [
      (ExploreSection.food, Icons.restaurant_rounded),
      (ExploreSection.products, Icons.shopping_bag_rounded),
      (ExploreSection.services, Icons.design_services_rounded),
      (ExploreSection.stays, Icons.hotel_rounded),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (final (section, icon) in sections)
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _openSearch(section: section, autofocus: false),
                child: Column(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: colors.chipUnselected,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(icon, color: colors.primaryText),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      section.label,
                      style: TextStyle(
                        color: colors.primaryText,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _emptyArea(_ExploreTheme colors) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 28, 28, 8),
      child: Column(
        children: [
          Icon(Icons.explore_outlined, size: 42, color: colors.secondaryText),
          const SizedBox(height: 12),
          Text(
            'Nothing here yet',
            style: WaUi.headline.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.primaryText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'No BarQody business is taking orders in this area yet. '
            'Try another city.',
            textAlign: TextAlign.center,
            style: WaUi.body.copyWith(color: colors.secondaryText),
          ),
          const SizedBox(height: 14),
          OutlinedButton(
            onPressed: _changeLocation,
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.primaryText,
              shape: const StadiumBorder(),
            ),
            child: const Text('Change location'),
          ),
        ],
      ),
    );
  }

  List<Widget> _itemSection(
    _ExploreTheme colors,
    ExploreSection section,
    String title,
  ) {
    final items =
        _items.where((i) => i.section == section.apiType).take(4).toList();
    if (items.isEmpty) return const [];
    return [
      const SizedBox(height: 14),
      _sectionHeader(
        title: title,
        colors: colors,
        onViewAll: () => _openSearch(section: section, autofocus: false),
      ),
      const SizedBox(height: 12),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ExploreItemWrap(items: items),
      ),
    ];
  }

  Widget _sectionHeader({
    required String title,
    required _ExploreTheme colors,
    VoidCallback? onViewAll,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 18,
                height: 1.2,
                letterSpacing: -0.3,
                color: colors.primaryText,
              ),
            ),
          ),
          if (onViewAll != null)
            InkWell(
              onTap: onViewAll,
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Text(
                  'See All',
                  style: TextStyle(
                    color: colors.secondaryText,
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ExploreDrawer extends StatelessWidget {
  final _ExploreTheme colors;
  final String locationHint;
  final VoidCallback onChangeLocation;
  final VoidCallback onSearch;
  final VoidCallback onCart;
  final VoidCallback onOrders;
  final VoidCallback onNotifications;
  final VoidCallback onBecomeBusiness;
  final VoidCallback onRewardOffers;

  const _ExploreDrawer({
    required this.colors,
    required this.locationHint,
    required this.onChangeLocation,
    required this.onSearch,
    required this.onCart,
    required this.onOrders,
    required this.onNotifications,
    required this.onBecomeBusiness,
    required this.onRewardOffers,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isPro = context.watch<ProfileProvider>().profile.isPro;
    final cartCount = context.watch<ExploreCartProvider>().itemCount;
    final l10n = context.l10n;
    final softBg = isDark ? const Color(0xFF111111) : const Color(0xFFF7F7F7);
    final cardBg = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final ink = isDark ? Colors.white : Colors.black;

    return Drawer(
      backgroundColor: softBg,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.black.withValues(alpha: 0.06),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : Colors.black.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.explore_rounded,
                      color: ink,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Explore',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: colors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Nearby shops, offers & more',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: colors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 16),
                children: [
                  _DrawerTile(
                    icon: Icons.location_on_rounded,
                    title: 'Location',
                    subtitle: locationHint,
                    colors: colors,
                    cardBg: cardBg,
                    onTap: onChangeLocation,
                  ),
                  _DrawerTile(
                    icon: Icons.search_rounded,
                    title: 'Search nearby',
                    subtitle: 'Items, services, catalog & shops',
                    colors: colors,
                    cardBg: cardBg,
                    onTap: onSearch,
                  ),
                  _DrawerTile(
                    icon: Icons.shopping_bag_outlined,
                    title: 'My cart',
                    subtitle: cartCount > 0
                        ? '$cartCount item${cartCount == 1 ? '' : 's'} waiting'
                        : 'Your bag is empty',
                    colors: colors,
                    cardBg: cardBg,
                    trailing: cartCount > 0
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: ink,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              '$cartCount',
                              style: TextStyle(
                                color: isDark ? Colors.black : Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          )
                        : null,
                    onTap: onCart,
                  ),
                  _DrawerTile(
                    icon: Icons.receipt_long_rounded,
                    title: 'My Orders & Bookings',
                    subtitle: 'Orders, appointments & stays',
                    colors: colors,
                    cardBg: cardBg,
                    onTap: onOrders,
                  ),
                  _DrawerTile(
                    icon: Icons.card_giftcard_rounded,
                    title: 'Reward offers',
                    subtitle: 'Stamps & freebies nearby',
                    colors: colors,
                    cardBg: cardBg,
                    onTap: onRewardOffers,
                  ),
                  _DrawerTile(
                    icon: Icons.notifications_none_rounded,
                    title: l10n.notifications,
                    subtitle: 'Updates & alerts',
                    colors: colors,
                    cardBg: cardBg,
                    onTap: onNotifications,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
                    child: Text(
                      'For your business',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: colors.mutedText,
                      ),
                    ),
                  ),
                  _DrawerTile(
                    icon: Icons.storefront_rounded,
                    title: isPro ? 'Business Pro' : 'Become a Business',
                    subtitle: isPro
                        ? 'You’re all set with Pro'
                        : 'List products & get nearby customers',
                    colors: colors,
                    cardBg: cardBg,
                    accentIcon: true,
                    onTap: onBecomeBusiness,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final _ExploreTheme colors;
  final Color cardBg;
  final VoidCallback onTap;
  final Widget? trailing;
  final bool accentIcon;

  const _DrawerTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.colors,
    required this.cardBg,
    required this.onTap,
    this.trailing,
    this.accentIcon = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ink = isDark ? Colors.white : Colors.black;
    final iconColor = ink;
    final iconBg = ink.withValues(alpha: isDark ? 0.10 : 0.06);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: cardBg,
        elevation: 0,
        shadowColor: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.06)
                    : Colors.black.withValues(alpha: 0.05),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: iconColor, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                          color: colors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.25,
                          fontWeight: FontWeight.w500,
                          color: colors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 6),
                  trailing!,
                ] else
                  Icon(
                    Icons.chevron_right_rounded,
                    color: colors.mutedText.withValues(alpha: 0.7),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ExploreBannerCarousel extends StatelessWidget {
  final PageController controller;
  final int currentPage;
  final List<ExploreBanner> banners;
  final ValueChanged<int> onPageChanged;
  final _ExploreTheme colors;
  final ValueChanged<ExploreBanner> onBannerTap;
  final VoidCallback onBecomeBusiness;
  final VoidCallback onExploreOffers;
  final bool fullBleed;
  final bool fillParent;

  const _ExploreBannerCarousel({
    required this.controller,
    required this.currentPage,
    required this.banners,
    required this.onPageChanged,
    required this.colors,
    required this.onBannerTap,
    required this.onBecomeBusiness,
    required this.onExploreOffers,
    this.fullBleed = false,
    this.fillParent = false,
  });

  List<ExploreBanner> get _slides {
    if (banners.isNotEmpty) return banners;
    return const [
      ExploreBanner(
        id: 'fallback-1',
        tag: 'STYLE',
        title: 'Fresh Looks,\nFresh Confidence',
        subtitle: 'Discover beauty & grooming near you',
        buttonText: 'EXPLORE',
        gradientStart: '#1F2937',
        gradientEnd: '#6B7280',
        actionType: 'offers',
      ),
      ExploreBanner(
        id: 'fallback-2',
        tag: 'NEAR YOU',
        title: 'Local Deals\nAround You',
        subtitle: 'Offers, shops & rewards nearby',
        buttonText: 'EXPLORE NOW',
        gradientStart: '#0F766E',
        gradientEnd: '#EA580C',
        actionType: 'offers',
      ),
      ExploreBanner(
        id: 'fallback-3',
        tag: 'BUSINESS',
        title: 'Become a\nBusiness',
        subtitle: 'List products, offers & get customers',
        buttonText: 'GET STARTED',
        gradientStart: '#18181B',
        gradientEnd: '#3F3F46',
        actionType: 'become_business',
      ),
    ];
  }

  Color _hex(String raw, Color fallback) {
    var hex = raw.trim().replaceFirst('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    if (hex.length != 8) return fallback;
    final value = int.tryParse(hex, radix: 16);
    return value == null ? fallback : Color(value);
  }

  VoidCallback _tapFor(ExploreBanner banner) {
    return () {
      if (banners.isEmpty) {
        if (banner.actionType == 'offers') {
          onExploreOffers();
        } else {
          onBecomeBusiness();
        }
        return;
      }
      onBannerTap(banner);
    };
  }

  @override
  Widget build(BuildContext context) {
    final slides = _slides;
    final topPad = fullBleed ? MediaQuery.paddingOf(context).top : 0.0;
    final height = fullBleed ? (topPad + 268) : 200.0;

    final pageView = PageView.builder(
      controller: controller,
      onPageChanged: onPageChanged,
      itemCount: slides.length,
      itemBuilder: (context, index) {
        final b = slides[index];
        final start = _hex(b.gradientStart, const Color(0xFF1F2937));
        final end = _hex(b.gradientEnd, const Color(0xFF6B7280));
        final hasOverlayText = b.tag.isNotEmpty ||
            b.title.isNotEmpty ||
            b.subtitle.isNotEmpty ||
            b.buttonText.isNotEmpty;
        final imageOnly = b.image.isNotEmpty && !hasOverlayText;
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: fullBleed ? 0 : 16),
          child: GestureDetector(
            onTap: _tapFor(b),
            child: Container(
              decoration: BoxDecoration(
                borderRadius:
                    fullBleed ? BorderRadius.zero : BorderRadius.circular(18),
                boxShadow: fullBleed
                    ? null
                    : [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (b.image.isNotEmpty)
                    CachedAppImage(
                      url: b.image,
                      fit: BoxFit.cover,
                      placeholder: const ImageShimmerPlaceholder(),
                      error: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [start, end],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                      ),
                    )
                  else
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [start, end],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                  // Soft scrim so white top bar stays readable
                  if (fullBleed)
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.center,
                          colors: [
                            Color(0x99000000),
                            Color(0x00000000),
                          ],
                        ),
                      ),
                    ),
                  if (!imageOnly && b.image.isNotEmpty && !fullBleed)
                    ColoredBox(
                      color: Colors.black.withValues(alpha: 0.35),
                    ),
                  if (!imageOnly)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        fullBleed ? topPad + 56 : 16,
                        20,
                        fullBleed ? 60 : 16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (!fullBleed && b.tag.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEA580C),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                b.tag,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ),
                          const Spacer(),
                          if (b.title.isNotEmpty)
                            Text(
                              b.title,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: fullBleed ? 28 : 22,
                                fontWeight: FontWeight.w800,
                                height: 1.1,
                                letterSpacing: -0.5,
                                fontFamily: 'Poppins',
                              ),
                            ),
                          if (b.subtitle.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              b.subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.92),
                                fontSize: fullBleed ? 13 : 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                          if (!fullBleed && b.buttonText.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                b.buttonText,
                                style: const TextStyle(
                                  color: Color(0xFF0F766E),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (fillParent) return pageView;

    return SizedBox(
      height: height,
      child: pageView,
    );
  }
}

IconData _materialIconFromName(String name) {
  switch (name) {
    case 'devices_rounded':
      return Icons.devices_rounded;
    case 'shopping_bag_rounded':
      return Icons.shopping_bag_rounded;
    case 'spa_rounded':
      return Icons.spa_rounded;
    case 'school_rounded':
      return Icons.school_rounded;
    case 'account_balance_rounded':
      return Icons.account_balance_rounded;
    case 'home_work_rounded':
      return Icons.home_work_rounded;
    case 'restaurant_rounded':
      return Icons.restaurant_rounded;
    case 'movie_rounded':
      return Icons.movie_rounded;
    case 'storefront_rounded':
      return Icons.storefront_rounded;
    case 'checkroom_rounded':
      return Icons.checkroom_rounded;
    default:
      return Icons.category_rounded;
  }
}

class _ExploreCategoryIconGrid extends StatelessWidget {
  final List<ExploreCategoryItem> categories;
  final String? selectedCategory;
  final _ExploreTheme colors;
  final ValueChanged<String?> onSelect;

  const _ExploreCategoryIconGrid({
    required this.categories,
    required this.selectedCategory,
    required this.colors,
    required this.onSelect,
  });

  List<ExploreCategoryItem> get _items {
    if (categories.isNotEmpty) return categories;
    return kBusinessCategories
        .asMap()
        .entries
        .map(
          (e) => ExploreCategoryItem(
            id: e.value,
            name: e.value,
            label: e.value,
            icon: 'category_rounded',
            sortOrder: e.key,
          ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Categories',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 17,
                  color: colors.primaryText,
                ),
              ),
              if (selectedCategory != null)
                GestureDetector(
                  onTap: () => onSelect(null),
                  child: Text(
                    'Clear Filter',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: colors.accent,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final cat = items[index];
              final label = cat.label.isNotEmpty
                  ? cat.label
                  : businessCategoryLabel(context, cat.name);
              final isSelected = selectedCategory == cat.name;
              final icon = _materialIconFromName(cat.icon);

              return GestureDetector(
                onTap: () => onSelect(cat.name),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.black : Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: isSelected
                          ? Colors.black
                          : const Color(0xFFE5E5EA),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Keep existing Flutter / API category icons — layout only.
                      if (cat.iconUrl.isNotEmpty)
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CachedAppImage(
                            url: cat.iconUrl,
                            fit: BoxFit.contain,
                            placeholder: const SizedBox.shrink(),
                            error: Icon(
                              icon,
                              size: 18,
                              color: isSelected
                                  ? Colors.white
                                  : colors.primaryText,
                            ),
                          ),
                        )
                      else
                        Icon(
                          icon,
                          size: 18,
                          color: isSelected
                              ? Colors.white
                              : colors.primaryText,
                        ),
                      const SizedBox(width: 8),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Colors.white
                              : colors.primaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ExplorePromoBanner extends StatelessWidget {
  final _ExploreTheme colors;
  final VoidCallback onTap;
  final VoidCallback? onDismiss;

  const _ExplorePromoBanner({
    required this.colors,
    required this.onTap,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const titleColor = Colors.white;
    const bodyColor = Color(0xFF94A3B8);
    const accentGreen = Color(0xFF10A375);
    const iconBgStart = Color(0xFF134E3A);
    const iconBgEnd = Color(0xFF0B3D2E);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F172A), Color(0xFF0B2E24)],
          ),
          border: Border.all(
            color: accentGreen.withValues(alpha: 0.28),
          ),
          boxShadow: [
            BoxShadow(
              color: accentGreen.withValues(alpha: 0.12),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [iconBgStart, iconBgEnd],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: accentGreen.withValues(alpha: 0.45),
                    ),
                  ),
                  child: const Icon(
                    Icons.storefront_rounded,
                    color: accentGreen,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                const Text(
                                  'Become a Business',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16,
                                    height: 1.2,
                                    letterSpacing: -0.2,
                                    color: titleColor,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accentGreen,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'PRO',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.4,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (onDismiss != null)
                            GestureDetector(
                              onTap: onDismiss,
                              child: const Padding(
                                padding: EdgeInsets.all(2),
                                child: Icon(
                                  Icons.close_rounded,
                                  size: 20,
                                  color: bodyColor,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        l10n.unlockBusinessProDescription,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: bodyColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: onTap,
                style: TextButton.styleFrom(
                  backgroundColor: accentGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n.tryBusinessPro,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 17,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FigmaOfferCard extends StatelessWidget {
  static const double cardWidth = 168;
  static const double listHeight = 204;

  final String title;
  final String brand;
  final String? imageUrl;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  const _FigmaOfferCard({
    required this.title,
    required this.brand,
    this.imageUrl,
    required this.onTap,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: cardWidth,
        height: listHeight,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFECECEF)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SizedBox(
                width: double.infinity,
                child: imageUrl != null && imageUrl!.isNotEmpty
                    ? CachedAppImage(
                        url: imageUrl!,
                        fit: BoxFit.cover,
                        placeholder: const ImageShimmerPlaceholder(),
                        error: Container(
                          color: const Color(0xFFF3F4F6),
                          child: const Icon(
                            Icons.local_offer_outlined,
                            color: Color(0xFF9CA3AF),
                          ),
                        ),
                      )
                    : Container(
                        color: const Color(0xFFF3F4F6),
                        child: const Icon(
                          Icons.local_offer_outlined,
                          color: Color(0xFF9CA3AF),
                          size: 32,
                        ),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      height: 1.2,
                      color: Colors.black,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                brand.isNotEmpty ? brand : 'Partner',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  height: 1.2,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.verified,
                              size: 14,
                              color: Color(0xFFFBBF24),
                            ),
                          ],
                        ),
                      ),
                      Material(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(10),
                        child: InkWell(
                          onTap: onAdd,
                          borderRadius: BorderRadius.circular(10),
                          child: const SizedBox(
                            width: 32,
                            height: 32,
                            child: Icon(
                              Icons.add,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RewardOfferCard {
  static const double cardWidth = 200;
  static const double previewRatio = 0.72;
  static double get previewHeight => cardWidth / previewRatio;
  static const double footerHeight = 118;
  static double get listHeight => previewHeight + footerHeight;
}


class _ExploreSkeleton extends StatelessWidget {
  final _ExploreTheme colors;

  const _ExploreSkeleton({required this.colors});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return AppShimmer(
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(bottom: 32, top: top),
        children: [
          const SizedBox(height: 8),

          // 1. Banner
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ShimmerBox(
              width: double.infinity,
              height: 200,
              borderRadius: 18,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              3,
              (i) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: ShimmerBox(
                  width: i == 0 ? 18 : 8,
                  height: 8,
                  borderRadius: 4,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // 2. Categories
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: ShimmerBox(width: 110, height: 17, borderRadius: 6),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 98,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: 6,
              separatorBuilder: (_, _) => const SizedBox(width: 16),
              itemBuilder: (_, _) => const _SkeletonCategoryChip(),
            ),
          ),

          const SizedBox(height: 24),

          // 3. Products nearby (2-col grid)
          _SkeletonSectionHeader(titleWidth: 148, borderColor: colors.border),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                const spacing = 12.0;
                final cardW = (constraints.maxWidth - spacing) / 2;
                final cardH = ShopProductCard.heightForWidth(cardW);
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: List.generate(
                    4,
                    (_) => SizedBox(
                      width: cardW,
                      height: cardH,
                      child: _SkeletonProductCard(
                        borderColor: colors.border,
                        width: cardW,
                        height: cardH,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 24),

          // 4. Reward Offers (horizontal)
          _SkeletonSectionHeader(titleWidth: 128, borderColor: colors.border),
          const SizedBox(height: 14),
          SizedBox(
            height: _RewardOfferCard.listHeight,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
              itemCount: 3,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (_, _) =>
                  _SkeletonRewardCard(borderColor: colors.border),
            ),
          ),

          const SizedBox(height: 24),

          // 5. Services (2-col grid, same card shape)
          _SkeletonSectionHeader(titleWidth: 88, borderColor: colors.border),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                const spacing = 12.0;
                final cardW = (constraints.maxWidth - spacing) / 2;
                final cardH = ShopProductCard.heightForWidth(cardW);
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: List.generate(
                    2,
                    (_) => SizedBox(
                      width: cardW,
                      height: cardH,
                      child: _SkeletonProductCard(
                        borderColor: colors.border,
                        width: cardW,
                        height: cardH,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 20),

          // 6. Businesses nearby (row cards)
          _SkeletonSectionHeader(titleWidth: 168, borderColor: colors.border),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                _SkeletonBusinessCard(borderColor: colors.border),
                const SizedBox(height: 12),
                _SkeletonBusinessCard(borderColor: colors.border),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonSectionHeader extends StatelessWidget {
  final double titleWidth;
  final Color borderColor;

  const _SkeletonSectionHeader({
    required this.titleWidth,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          ShimmerBox(width: titleWidth, height: 18, borderRadius: 6),
          const Spacer(),
          const ShimmerBox(width: 56, height: 14, borderRadius: 6),
        ],
      ),
    );
  }
}

class _SkeletonCategoryChip extends StatelessWidget {
  const _SkeletonCategoryChip();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 72,
      child: Column(
        children: [
          ShimmerBox(width: 58, height: 58, borderRadius: 18),
          SizedBox(height: 6),
          ShimmerBox(width: 48, height: 10, borderRadius: 4),
          SizedBox(height: 4),
          ShimmerBox(width: 36, height: 10, borderRadius: 4),
        ],
      ),
    );
  }
}

class _SkeletonRewardCard extends StatelessWidget {
  final Color borderColor;

  const _SkeletonRewardCard({required this.borderColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _RewardOfferCard.cardWidth,
      height: _RewardOfferCard.listHeight,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor.withValues(alpha: 0.8)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                ShimmerBox(
                  width: _RewardOfferCard.cardWidth,
                  height: _RewardOfferCard.previewHeight,
                  borderRadius: 0,
                ),
                const Positioned(
                  top: 10,
                  left: 10,
                  child: ShimmerBox(width: 72, height: 22, borderRadius: 14),
                ),
              ],
            ),
          ),
          SizedBox(
            height: _RewardOfferCard.footerHeight,
            child: const Padding(
              padding: EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBox(width: 140, height: 14, borderRadius: 6),
                  SizedBox(height: 6),
                  ShimmerBox(width: 96, height: 12, borderRadius: 6),
                  Spacer(),
                  ShimmerBox(
                    width: double.infinity,
                    height: 32,
                    borderRadius: 12,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonProductCard extends StatelessWidget {
  final Color borderColor;
  final double width;
  final double height;

  const _SkeletonProductCard({
    required this.borderColor,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final imageH = width / ShopProductCard.imageAspectRatio;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ShimmerBox(
                width: width,
                height: imageH,
                borderRadius: 0,
              ),
              const Positioned(
                top: 8,
                left: 8,
                child: ShimmerBox(width: 78, height: 20, borderRadius: 20),
              ),
            ],
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBox(width: width * 0.78, height: 12, borderRadius: 6),
                  const SizedBox(height: 6),
                  ShimmerBox(width: width * 0.55, height: 12, borderRadius: 6),
                  const SizedBox(height: 8),
                  const ShimmerBox(width: 92, height: 18, borderRadius: 12),
                  const SizedBox(height: 8),
                  ShimmerBox(width: width * 0.62, height: 10, borderRadius: 6),
                  const SizedBox(height: 6),
                  const ShimmerBox(width: 80, height: 12, borderRadius: 6),
                  const Spacer(),
                  ShimmerBox(width: width - 20, height: 1, borderRadius: 1),
                  const SizedBox(height: 8),
                  const ShimmerBox(width: 72, height: 15, borderRadius: 6),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonBusinessCard extends StatelessWidget {
  final Color borderColor;

  const _SkeletonBusinessCard({required this.borderColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor.withValues(alpha: 0.6)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(width: 68, height: 68, borderRadius: 34),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: ShimmerBox(
                          width: 140,
                          height: 14,
                          borderRadius: 6,
                        ),
                      ),
                    ),
                    ShimmerBox(width: 18, height: 18, borderRadius: 6),
                  ],
                ),
                SizedBox(height: 6),
                ShimmerBox(width: 100, height: 11, borderRadius: 6),
                SizedBox(height: 12),
                Row(
                  children: [
                    ShimmerBox(width: 72, height: 12, borderRadius: 6),
                    Spacer(),
                    ShimmerBox(width: 58, height: 28, borderRadius: 24),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget _exploreImage(String? url, IconData icon, _ExploreTheme colors) {
  final fallback = DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [colors.imageFallbackStart, colors.imageFallbackEnd],
      ),
    ),
    child: Icon(icon, size: 34, color: colors.imageFallbackIcon),
  );

  if (url == null || url.isEmpty) return fallback;

  return CachedAppImage(
    url: url,
    fit: BoxFit.cover,
    placeholder: const ImageShimmerPlaceholder(),
    error: fallback,
  );
}
