import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tapni_app/models/explore_business.dart';
import 'package:tapni_app/models/explore_filters.dart';
import 'package:tapni_app/repository/explore_repo.dart';
import 'package:tapni_app/utils/api_error_messages.dart';
import 'package:tapni_app/utils/business_categories.dart';
import 'package:tapni_app/utils/constant.dart';
import 'package:tapni_app/utils/explore_location.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/explore_cards.dart';
import 'package:tapni_app/widgets/explore_filter_sheet.dart';
import 'package:tapni_app/widgets/explore_location_sheet.dart';
import 'package:tapni_app/widgets/profile_screen_shimmer.dart';

enum ExploreSection {
  all('', 'All', 'shops, food, services'),
  shops('business', 'Shops', 'shops'),
  food('food', 'Food', 'food'),
  products('products', 'Products', 'products'),
  services('services', 'Services', 'services'),
  stays('stays', 'Stays', 'stays');

  final String apiType;
  final String label;
  final String noun;

  const ExploreSection(this.apiType, this.label, this.noun);

  bool get isItems => this != shops;
  bool get hasOpenHours => this == all || this == shops || this == food;
  bool get hasDelivery => hasOpenHours || this == products;
}

const _recentKey = 'explore_recent_searches';
const _recentLimit = 6;
const _previewShops = 3;
const _previewItems = 4;

const _sortLabels = {
  'distance': 'Nearest',
  'rating': 'Top rated',
  'price_asc': 'Price: low to high',
  'price_desc': 'Price: high to low',
};

class _Results {
  List<ExploreItem> items = [];
  List<ExploreBusiness> businesses = [];
  int page = 0;
  int total = 0;
  bool hasMore = true;
  bool loading = false;
  String? error;
  String key = '';

  bool get isEmpty => items.isEmpty && businesses.isEmpty;
}

class ExploreSearchScreen extends StatefulWidget {
  final List<ExploreCategoryItem> categories;
  final ExploreLocation? location;
  final ExploreSection initialSection;
  final ExploreFilters filters;
  final bool autofocus;

  const ExploreSearchScreen({
    super.key,
    this.categories = const [],
    this.location,
    this.initialSection = ExploreSection.all,
    this.filters = const ExploreFilters(),
    this.autofocus = true,
  });

  @override
  State<ExploreSearchScreen> createState() => _ExploreSearchScreenState();
}

class _ExploreSearchScreenState extends State<ExploreSearchScreen> {
  final _repo = ExploreRepo();
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  final _scrollController = ScrollController();
  final Map<ExploreSection, _Results> _results = {
    for (final s in ExploreSection.values) s: _Results(),
  };

  late ExploreSection _section = widget.initialSection;
  late ExploreFilters _filters = widget.filters;
  late ExploreLocation? _location = widget.location;
  Timer? _debounce;
  String _query = '';
  List<String> _recent = [];

  _Results get _current => _results[_section]!;

  Map<String, String> get _filterQuery => _filters.toQuery(
    items: _section.isItems,
    openHours: _section.hasOpenHours,
    deliverable: _section.hasDelivery,
  );

  String get _requestKey => [
    _query,
    _filters.industry,
    _filterQuery,
    _location?.latitude,
    _location?.longitude,
    _location?.radiusKm,
  ].join('|');

  List<String> get _categoryNames {
    final fromApi = widget.categories
        .map((c) => c.name.trim())
        .where((n) => n.isNotEmpty)
        .toList();
    return fromApi.isNotEmpty ? fromApi : kBusinessCategories;
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadRecent();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _reload();
    });
  }

  @override
  void dispose() {
    _remember(_query);
    _debounce?.cancel();
    _searchController.dispose();
    _searchFocus.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadRecent() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _recent = prefs.getStringList(_recentKey) ?? []);
  }

  Future<void> _remember(String value) async {
    final term = value.trim();
    if (term.length < 2) return;
    _recent = [
      term,
      ..._recent.where((r) => r.toLowerCase() != term.toLowerCase()),
    ].take(_recentLimit).toList();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_recentKey, _recent);
  }

  Future<void> _clearRecent() async {
    setState(() => _recent = []);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_recentKey);
  }

  void _onScroll() {
    if (_section == ExploreSection.all) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 280) {
      final results = _current;
      if (!results.loading && results.hasMore && results.error == null) {
        _fetch(results.page + 1);
      }
    }
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 400),
      () => _applyQuery(value),
    );
    setState(() {});
  }

  void _applyQuery(String value) {
    _debounce?.cancel();
    final next = value.trim();
    if (!mounted || next == _query) return;
    _query = next;
    _reload();
  }

  void _setQuery(String value) {
    _searchController.text = value;
    _searchFocus.unfocus();
    _applyQuery(value);
    setState(() {});
  }

  Future<void> _reload() {
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
    return _fetch(1);
  }

  Future<void> _fetch(int page) async {
    final section = _section;
    final results = _results[section]!;
    final key = _requestKey;
    setState(() {
      results.loading = true;
      results.error = null;
      results.key = key;
      if (page == 1) {
        results.items = [];
        results.businesses = [];
        results.total = 0;
        results.hasMore = true;
      }
    });

    final res = await _repo.getNearby(
      lat: _location?.latitude,
      lng: _location?.longitude,
      radiusKm: (_location?.radiusKm ?? 25).toDouble(),
      industry: _filters.industry,
      q: _query.isEmpty ? null : _query,
      type: section.apiType,
      page: page,
      filters: _filterQuery,
    );

    if (!mounted || results.key != key) return;

    setState(() {
      results.loading = false;
      if (!res.success) {
        results.error = ApiErrorMessages.sanitize(
          res.message,
          fallback: 'Could not load results',
        );
        return;
      }
      final parsed = _repo.parseNearby(res.data);
      results.items = [...results.items, ...parsed.items];
      results.businesses = [...results.businesses, ...parsed.businesses];
      results.page = page;
      results.total = parsed.total;
      results.hasMore = parsed.hasMore;
    });
  }

  void _selectSection(ExploreSection section) {
    if (section == _section) return;
    setState(() => _section = section);
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
    if (_current.key != _requestKey) _fetch(1);
  }

  void _applyFilters(ExploreFilters next) {
    setState(() => _filters = next);
    _reload();
  }

  ExploreFilters _copyFilters({
    String? sort,
    double? Function()? minRating,
    bool? dealsOnly,
    bool? openNow,
    bool? delivery,
  }) => ExploreFilters(
    sort: sort ?? _filters.sort,
    minPrice: _filters.minPrice,
    maxPrice: _filters.maxPrice,
    minRating: minRating == null ? _filters.minRating : minRating(),
    dealsOnly: dealsOnly ?? _filters.dealsOnly,
    openNow: openNow ?? _filters.openNow,
    delivery: delivery ?? _filters.delivery,
    industry: _filters.industry,
  );

  Future<void> _openFilters() async {
    _searchFocus.unfocus();
    final next = await showExploreFilterSheet(
      context,
      filters: _filters,
      categories: _categoryNames,
      items: _section.isItems,
      openHours: _section.hasOpenHours,
      deliverable: _section.hasDelivery,
    );
    if (next == null || !mounted) return;
    _applyFilters(next);
  }

  Future<void> _openLocation() async {
    _searchFocus.unfocus();
    final next = await showExploreLocationSheet(context, current: _location);
    if (next == null || !mounted) return;
    await next.save();
    if (!mounted) return;
    setState(() {
      _location = next;
      _filters = _filters.withoutPrice();
    });
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ExplorePalette.of(context);
    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _header(palette),
            _locationRow(palette),
            _tabs(palette),
            _quickFilters(palette),
            Expanded(child: _buildResults(palette)),
          ],
        ),
      ),
    );
  }

  Widget _header(ExplorePalette palette) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(WaUi.radiusPill),
      borderSide: BorderSide.none,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 16, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            icon: Icon(Icons.arrow_back_rounded, color: palette.text),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: 2),
          Expanded(
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocus,
              autofocus: widget.autofocus,
              textInputAction: TextInputAction.search,
              onChanged: _onQueryChanged,
              onSubmitted: (value) {
                _applyQuery(value);
                _remember(value);
              },
              style: TextStyle(fontSize: 15, color: palette.text),
              decoration: InputDecoration(
                filled: true,
                fillColor: palette.fill,
                isDense: true,
                hintText: 'Search ${_section.noun}',
                hintStyle: TextStyle(color: palette.muted, fontSize: 15),
                prefixIcon: Icon(Icons.search, size: 20, color: palette.muted),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear',
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: palette.muted,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          _applyQuery('');
                          setState(() {});
                          _searchFocus.requestFocus();
                        },
                      ),
                border: border,
                enabledBorder: border,
                focusedBorder: border,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _locationRow(ExplorePalette palette) {
    final location = _location;
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 16, 0),
        child: InkWell(
          onTap: _openLocation,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: palette.muted,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    location == null
                        ? 'Set your location'
                        : '${isolateText(location.label)} · ${location.radiusKm} km',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: palette.muted, fontSize: 13),
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: palette.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabs(ExplorePalette palette) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: palette.border)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            for (final section in ExploreSection.values)
              InkWell(
                onTap: () => _selectSection(section),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  padding: const EdgeInsets.fromLTRB(0, 10, 0, 9),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        width: 2,
                        color: _section == section
                            ? palette.text
                            : Colors.transparent,
                      ),
                    ),
                  ),
                  child: Text(
                    section.label,
                    style: TextStyle(
                      color: _section == section ? palette.text : palette.muted,
                      fontSize: 14,
                      fontWeight: _section == section
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _quickFilters(ExplorePalette palette) {
    final count = _filters.activeCount;
    final industry = _filters.industry;
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 9, 8, 9),
        children: [
          _pill(
            palette,
            label: count > 0 ? 'Filters · $count' : 'Filters',
            icon: Icons.tune_rounded,
            selected: count > 0,
            onTap: _openFilters,
          ),
          if (industry != null)
            _pill(
              palette,
              label: businessCategoryLabel(context, industry),
              trailing: Icons.close_rounded,
              selected: true,
              onTap: () => _applyFilters(_filters.withoutIndustry()),
            ),
          _pill(
            palette,
            label: 'Deals',
            selected: _filters.dealsOnly,
            onTap: () =>
                _applyFilters(_copyFilters(dealsOnly: !_filters.dealsOnly)),
          ),
          if (_section.hasOpenHours)
            _pill(
              palette,
              label: 'Open now',
              selected: _filters.openNow,
              onTap: () =>
                  _applyFilters(_copyFilters(openNow: !_filters.openNow)),
            ),
          if (_section.hasDelivery)
            _pill(
              palette,
              label: 'Delivery',
              selected: _filters.delivery,
              onTap: () =>
                  _applyFilters(_copyFilters(delivery: !_filters.delivery)),
            ),
          if (Constants.reviewsEnabled)
            _pill(
              palette,
              label: '4★ & up',
              selected: _filters.minRating == 4,
              onTap: () => _applyFilters(
                _copyFilters(
                  minRating: () => _filters.minRating == 4 ? null : 4,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _pill(
    ExplorePalette palette, {
    required String label,
    required VoidCallback onTap,
    bool selected = false,
    IconData? icon,
    IconData? trailing,
  }) {
    final color = selected ? palette.inverse : palette.text;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: selected ? palette.text : palette.surface,
        shape: StadiumBorder(
          side: BorderSide(color: selected ? palette.text : palette.border),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 16, color: color),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 4),
                  Icon(trailing, size: 15, color: color),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResults(ExplorePalette palette) {
    final results = _current;
    final loadingFirst =
        results.isEmpty && (results.loading || results.page == 0);
    final isAll = _section == ExploreSection.all;
    final bottom = 32 + MediaQuery.paddingOf(context).bottom;

    return RefreshIndicator(
      color: palette.text,
      onRefresh: _reload,
      child: ListView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(16, 4, 16, bottom),
        children: [
          if (isAll && _query.isEmpty) ..._discover(palette),
          if (results.isEmpty && results.error != null)
            _failed()
          else if (loadingFirst)
            _SearchSkeleton(grid: _section.isItems && !isAll)
          else if (results.isEmpty)
            _noResults()
          else if (isAll)
            ..._allResults(palette, results)
          else
            ..._sectionResults(palette, results),
        ],
      ),
    );
  }

  List<Widget> _discover(ExplorePalette palette) {
    return [
      if (_recent.isNotEmpty) ...[
        _title(
          palette,
          'Recent searches',
          action: 'Clear',
          onAction: _clearRecent,
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final term in _recent)
              _chip(
                palette,
                term,
                () => _setQuery(term),
                icon: Icons.history_rounded,
              ),
          ],
        ),
        const SizedBox(height: 8),
      ],
      if (_filters.industry == null) ...[
        _title(palette, 'Browse categories'),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _categoryNames.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, index) {
              final name = _categoryNames[index];
              return _chip(palette, businessCategoryLabel(context, name), () {
                _searchFocus.unfocus();
                _applyFilters(
                  ExploreFilters(
                    sort: _filters.sort,
                    minPrice: _filters.minPrice,
                    maxPrice: _filters.maxPrice,
                    minRating: _filters.minRating,
                    dealsOnly: _filters.dealsOnly,
                    openNow: _filters.openNow,
                    delivery: _filters.delivery,
                    industry: name,
                  ),
                );
              });
            },
          ),
        ),
        const SizedBox(height: 8),
      ],
    ];
  }

  List<Widget> _allResults(ExplorePalette palette, _Results results) {
    Widget? seeAll(ExploreSection section, List<ExploreItem> items) {
      if (items.isEmpty) return null;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title(
            palette,
            section.label,
            action: 'See all',
            onAction: () => _selectSection(section),
          ),
          ExploreItemWrap(items: items.take(_previewItems).toList()),
        ],
      );
    }

    List<ExploreItem> of(ExploreSection section) =>
        results.items.where((i) => i.section == section.apiType).toList();

    return [
      if (results.businesses.isNotEmpty) ...[
        _title(
          palette,
          'Shops',
          action: results.total > _previewShops ? 'See all' : null,
          onAction: () => _selectSection(ExploreSection.shops),
        ),
        for (final biz in results.businesses.take(_previewShops))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ExploreBusinessTile(business: biz),
          ),
      ],
      for (final section in const [
        ExploreSection.food,
        ExploreSection.products,
        ExploreSection.services,
        ExploreSection.stays,
      ])
        ?seeAll(section, of(section)),
    ];
  }

  List<Widget> _sectionResults(ExplorePalette palette, _Results results) {
    final count = results.total;
    return [
      Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '$count ${count == 1 ? 'result' : 'results'}',
                style: TextStyle(color: palette.muted, fontSize: 13),
              ),
            ),
            _sortButton(palette),
          ],
        ),
      ),
      if (_section.isItems)
        ExploreItemWrap(items: results.items)
      else
        for (final biz in results.businesses)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ExploreBusinessTile(business: biz),
          ),
      if (results.loading)
        Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: palette.text,
            ),
          ),
        )
      else if (results.error != null)
        TextButton(
          onPressed: () => _fetch(results.page + 1),
          style: TextButton.styleFrom(foregroundColor: palette.text),
          child: const Text('Could not load more. Try again'),
        )
      else if (results.hasMore)
        TextButton(
          onPressed: () => _fetch(results.page + 1),
          style: TextButton.styleFrom(foregroundColor: palette.text),
          child: const Text('Show more'),
        ),
    ];
  }

  Widget _sortButton(ExplorePalette palette) {
    final options = _sortLabels.entries.where(
      (e) => _section.isItems || !e.key.startsWith('price'),
    );
    final current = options.any((e) => e.key == _filters.sort)
        ? _filters.sort
        : 'distance';
    return PopupMenuButton<String>(
      tooltip: 'Sort',
      initialValue: current,
      color: palette.surface,
      surfaceTintColor: Colors.transparent,
      position: PopupMenuPosition.under,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(WaUi.radiusMd),
      ),
      onSelected: (sort) => _applyFilters(_copyFilters(sort: sort)),
      itemBuilder: (_) => [
        for (final option in options)
          PopupMenuItem(
            value: option.key,
            child: Text(
              option.value,
              style: TextStyle(color: palette.text, fontSize: 14),
            ),
          ),
      ],
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.swap_vert_rounded, size: 18, color: palette.text),
          const SizedBox(width: 4),
          Text(
            _sortLabels[current]!,
            style: TextStyle(
              color: palette.text,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _title(
    ExplorePalette palette,
    String text, {
    String? action,
    VoidCallback? onAction,
  }) {
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: palette.text,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (action != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: palette.muted,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                minimumSize: const Size(0, 36),
              ),
              child: Text(action),
            ),
        ],
      ),
    );
  }

  Widget _chip(
    ExplorePalette palette,
    String label,
    VoidCallback onTap, {
    IconData? icon,
  }) {
    return Material(
      color: palette.fill,
      borderRadius: BorderRadius.circular(WaUi.radiusPill),
      child: InkWell(
        borderRadius: BorderRadius.circular(WaUi.radiusPill),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: palette.muted),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: palette.text, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _failed() => _Message(
    icon: Icons.wifi_off_rounded,
    title: _current.error!,
    subtitle: 'Check your connection and try again.',
    action: 'Try again',
    onAction: _reload,
  );

  Widget _noResults() {
    final filtered = _filters.activeCount > 0;
    final searched = _query.isNotEmpty;
    final noun = _section == ExploreSection.all ? 'results' : _section.noun;
    return _Message(
      icon: Icons.search_off_rounded,
      title: searched
          ? 'No $noun for "$_query"'
          : filtered
          ? 'No $noun match'
          : 'No $noun here yet',
      subtitle: filtered
          ? 'Try removing some filters.'
          : searched
          ? 'Check the spelling or try a shorter word.'
          : 'Try another city or a bigger distance.',
      action: filtered ? 'Clear filters' : 'Change location',
      onAction: filtered
          ? () => _applyFilters(const ExploreFilters())
          : _openLocation,
    );
  }
}

class _SearchSkeleton extends StatelessWidget {
  final bool grid;

  const _SearchSkeleton({required this.grid});

  @override
  Widget build(BuildContext context) {
    final palette = ExplorePalette.of(context);
    Widget box(double height) => palette.isDark
        ? Container(
            height: height,
            decoration: BoxDecoration(
              color: palette.fill,
              borderRadius: BorderRadius.circular(WaUi.radiusLg),
            ),
          )
        : ShimmerBox(
            width: double.infinity,
            height: height,
            borderRadius: WaUi.radiusLg,
          );

    final body = Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          for (var i = 0; i < (grid ? 3 : 5); i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: grid
                  ? Row(
                      children: [
                        Expanded(child: box(200)),
                        const SizedBox(width: 12),
                        Expanded(child: box(200)),
                      ],
                    )
                  : box(100),
            ),
        ],
      ),
    );
    return palette.isDark ? body : AppShimmer(child: body);
  }
}

class _Message extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String action;
  final VoidCallback onAction;

  const _Message({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.action,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final palette = ExplorePalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 40, 8, 0),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: palette.fill,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 28, color: palette.muted),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: palette.text,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(color: palette.muted, fontSize: 13),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: onAction,
            style: OutlinedButton.styleFrom(
              foregroundColor: palette.text,
              side: BorderSide(color: palette.border),
              shape: const StadiumBorder(),
            ),
            child: Text(action),
          ),
        ],
      ),
    );
  }
}
