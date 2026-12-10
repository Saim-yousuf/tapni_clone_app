import 'dart:async';

import 'package:flutter/material.dart';
import 'package:tapni_app/models/explore_business.dart';
import 'package:tapni_app/models/explore_filters.dart';
import 'package:tapni_app/repository/explore_repo.dart';
import 'package:tapni_app/utils/api_error_messages.dart';
import 'package:tapni_app/utils/business_categories.dart';
import 'package:tapni_app/utils/explore_location.dart';
import 'package:tapni_app/utils/theme.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';
import 'package:tapni_app/widgets/explore_cards.dart';
import 'package:tapni_app/widgets/explore_filter_sheet.dart';
import 'package:tapni_app/widgets/explore_location_sheet.dart';

enum ExploreSection {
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
  bool get hasOpenHours => this == shops || this == food;
  bool get hasDelivery => this == shops || this == food || this == products;
}

class _Results {
  List<ExploreItem> items = [];
  List<ExploreBusiness> businesses = [];
  int page = 0;
  int total = 0;
  bool hasMore = true;
  bool loading = false;
  String? error;
  String key = '';

  int get length => items.length + businesses.length;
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
    this.initialSection = ExploreSection.shops,
    this.filters = const ExploreFilters(),
    this.autofocus = true,
  });

  @override
  State<ExploreSearchScreen> createState() => _ExploreSearchScreenState();
}

class _ExploreSearchScreenState extends State<ExploreSearchScreen> {
  final _repo = ExploreRepo();
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  final Map<ExploreSection, _Results> _results = {
    for (final s in ExploreSection.values) s: _Results(),
  };

  late ExploreSection _section = widget.initialSection;
  late ExploreFilters _filters = widget.filters;
  late ExploreLocation? _location = widget.location;
  Timer? _debounce;
  String _query = '';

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

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _reload();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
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
    _debounce = Timer(const Duration(milliseconds: 400), () {
      final next = value.trim();
      if (!mounted || next == _query) return;
      _query = next;
      _reload();
    });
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

  Future<void> _openFilters() async {
    final fromApi = widget.categories
        .map((c) => c.name.trim())
        .where((n) => n.isNotEmpty)
        .toList();
    final next = await showExploreFilterSheet(
      context,
      filters: _filters,
      categories: fromApi.isNotEmpty ? fromApi : kBusinessCategories,
      items: _section.isItems,
      openHours: _section.hasOpenHours,
      deliverable: _section.hasDelivery,
    );
    if (next == null || !mounted) return;
    setState(() => _filters = next);
    _reload();
  }

  Future<void> _openLocation() async {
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.onSurface;
    final fill = isDark ? const Color(0xFF3A3B3C) : const Color(0xFFF2F2F7);
    final accent = isDark ? AppTheme.secondaryWhite : AppTheme.primaryBlack;
    final onAccent = isDark ? Colors.black : Colors.white;
    final location = _location;
    final noBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: BorderSide.none,
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Row(
                children: [
                  CircleBackButton(
                    color: isDark ? const Color(0xFF3A3B3C) : null,
                    iconColor: isDark ? Colors.white : null,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: TextField(
                        controller: _searchController,
                        autofocus: widget.autofocus,
                        textInputAction: TextInputAction.search,
                        onChanged: _onQueryChanged,
                        style: TextStyle(fontSize: 15, color: primary),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: fill,
                          isDense: true,
                          hintText: 'Search ${_section.noun}',
                          prefixIcon: const Icon(Icons.search, size: 20),
                          suffixIcon: _searchController.text.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.close, size: 18),
                                  onPressed: () {
                                    _searchController.clear();
                                    _onQueryChanged('');
                                  },
                                ),
                          border: noBorder,
                          enabledBorder: noBorder,
                          focusedBorder: noBorder,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Material(
                    color: accent,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _openFilters,
                      child: SizedBox(
                        width: 44,
                        height: 44,
                        child: Center(
                          child: Badge(
                            isLabelVisible: _filters.activeCount > 0,
                            label: Text('${_filters.activeCount}'),
                            backgroundColor: const Color(0xFF10A375),
                            child: Icon(
                              Icons.tune_rounded,
                              color: onAccent,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 16, 2),
              child: TextButton.icon(
                onPressed: _openLocation,
                style: TextButton.styleFrom(foregroundColor: primary),
                icon: const Icon(Icons.location_on_rounded, size: 18),
                label: Text(
                  location == null
                      ? 'Set your location'
                      : '${location.label} · ${location.radiusKm} km',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final section in ExploreSection.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(section.label),
                        selected: _section == section,
                        showCheckmark: false,
                        selectedColor: accent,
                        side: BorderSide.none,
                        shape: const StadiumBorder(),
                        backgroundColor: fill,
                        labelStyle: TextStyle(
                          color: _section == section ? onAccent : primary,
                          fontWeight: FontWeight.w700,
                        ),
                        onSelected: (_) => _selectSection(section),
                      ),
                    ),
                ],
              ),
            ),
            if (_filters.industry != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: InputChip(
                  label: Text(
                    businessCategoryLabel(context, _filters.industry!),
                  ),
                  onDeleted: () {
                    setState(() => _filters = _filters.withoutIndustry());
                    _reload();
                  },
                ),
              ),
            Expanded(child: _buildResults()),
          ],
        ),
      ),
    );
  }

  Widget _buildResults() {
    final results = _current;
    if (results.length == 0) {
      if (results.loading) {
        return const Center(child: CircularProgressIndicator());
      }
      final filtered = _query.isNotEmpty || _filters.activeCount > 0;
      final failed = results.error != null;
      return _Message(
        icon: failed ? Icons.wifi_off_rounded : Icons.search_off,
        title: results.error ??
            (filtered
                ? 'No ${_section.noun} match'
                : 'No ${_section.noun} here yet'),
        subtitle: failed
            ? 'Check your connection and try again.'
            : filtered
                ? 'Try fewer filters or a bigger distance.'
                : 'Try another city or a bigger distance.',
        action: failed ? 'Try again' : 'Change location',
        onAction: failed ? _reload : _openLocation,
      );
    }

    return RefreshIndicator(
      onRefresh: _reload,
      child: ListView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text('${results.total} found', style: WaUi.caption),
          ),
          if (_section.isItems)
            ExploreItemWrap(items: results.items)
          else
            for (final biz in results.businesses)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ExploreBusinessTile(business: biz),
              ),
          if (results.loading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: CircularProgressIndicator(strokeWidth: 2.4),
              ),
            )
          else if (results.error != null)
            TextButton(
              onPressed: () => _fetch(results.page + 1),
              child: const Text('Could not load more. Try again'),
            )
          else if (results.hasMore)
            TextButton(
              onPressed: () => _fetch(results.page + 1),
              child: const Text('Show more'),
            ),
        ],
      ),
    );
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
    final primary = Theme.of(context).colorScheme.onSurface;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 0),
      children: [
        Icon(icon, size: 40, color: WaUi.secondaryText),
        const SizedBox(height: 12),
        Text(
          title,
          textAlign: TextAlign.center,
          style: WaUi.title.copyWith(color: primary),
        ),
        const SizedBox(height: 8),
        Text(subtitle, textAlign: TextAlign.center, style: WaUi.caption),
        const SizedBox(height: 16),
        Center(
          child: OutlinedButton(
            onPressed: onAction,
            style: OutlinedButton.styleFrom(
              foregroundColor: primary,
              shape: const StadiumBorder(),
            ),
            child: Text(action),
          ),
        ),
      ],
    );
  }
}
