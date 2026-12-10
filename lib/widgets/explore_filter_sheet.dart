import 'package:flutter/material.dart';
import 'package:tapni_app/models/explore_filters.dart';
import 'package:tapni_app/utils/business_categories.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';

Future<ExploreFilters?> showExploreFilterSheet(
  BuildContext context, {
  required ExploreFilters filters,
  required List<String> categories,
  required bool items,
  required bool openHours,
  required bool deliverable,
}) {
  return showModalBottomSheet<ExploreFilters>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _FilterSheet(
      filters: filters,
      categories: categories,
      items: items,
      openHours: openHours,
      deliverable: deliverable,
    ),
  );
}

class _FilterSheet extends StatefulWidget {
  final ExploreFilters filters;
  final List<String> categories;
  final bool items;
  final bool openHours;
  final bool deliverable;

  const _FilterSheet({
    required this.filters,
    required this.categories,
    required this.items,
    required this.openHours,
    required this.deliverable,
  });

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String _sort = widget.filters.sort;
  late double? _rating = widget.filters.minRating;
  late bool _deals = widget.filters.dealsOnly;
  late bool _open = widget.filters.openNow;
  late bool _delivery = widget.filters.delivery;
  late String? _industry = widget.filters.industry;
  late final _min = TextEditingController(text: _text(widget.filters.minPrice));
  late final _max = TextEditingController(text: _text(widget.filters.maxPrice));

  static String _text(double? v) {
    if (v == null) return '';
    return v == v.roundToDouble() ? '${v.round()}' : '$v';
  }

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  void _reset() {
    setState(() {
      _sort = 'distance';
      _rating = null;
      _deals = false;
      _open = false;
      _delivery = false;
      _industry = null;
      _min.clear();
      _max.clear();
    });
  }

  void _apply() {
    var min = double.tryParse(_min.text.trim());
    var max = double.tryParse(_max.text.trim());
    if (min != null && max != null && min > max) {
      final swap = min;
      min = max;
      max = swap;
    }
    Navigator.pop(
      context,
      ExploreFilters(
        sort: _sort,
        minPrice: min,
        maxPrice: max,
        minRating: _rating,
        dealsOnly: _deals,
        openNow: _open,
        delivery: _delivery,
        industry: _industry,
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: Colors.black,
      backgroundColor: const Color(0xFFF0F2F5),
      side: BorderSide.none,
      shape: const StadiumBorder(),
      labelStyle: TextStyle(
        color: selected ? Colors.white : Colors.black,
        fontWeight: FontWeight.w700,
        fontSize: 13,
      ),
      onSelected: (_) => setState(onTap),
    );
  }

  Widget _heading(String title) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          title,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      );

  Widget _section(String title, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _heading(title),
          Wrap(spacing: 8, runSpacing: 8, children: children),
        ],
      ),
    );
  }

  Widget _priceField(TextEditingController controller, String label) {
    return Expanded(
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        style: const TextStyle(color: Colors.black),
        decoration: WaUi.fieldDecoration(labelText: label),
      ),
    );
  }

  Widget _toggle(String label, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      activeThumbColor: Colors.white,
      activeTrackColor: Colors.black,
      title: Text(
        label,
        style: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w700,
        ),
      ),
      value: value,
      onChanged: (v) => setState(() => onChanged(v)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Material(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: media.size.height * 0.82),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SheetHeader(
                title: 'Filters',
                onBack: () => Navigator.pop(context),
                trailing: TextButton(
                  onPressed: _reset,
                  child: const Text(
                    'Reset',
                    style: TextStyle(
                      color: WaUi.secondaryText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                  children: [
                    _section('Sort by', [
                      _chip('Nearest', _sort == 'distance',
                          () => _sort = 'distance'),
                      _chip('Top rated', _sort == 'rating',
                          () => _sort = 'rating'),
                      if (widget.items) ...[
                        _chip('Price: low to high', _sort == 'price_asc',
                            () => _sort = 'price_asc'),
                        _chip('Price: high to low', _sort == 'price_desc',
                            () => _sort = 'price_desc'),
                      ],
                    ]),
                    if (widget.items) ...[
                      _heading('Price'),
                      Row(
                        children: [
                          _priceField(_min, 'Min'),
                          const SizedBox(width: 12),
                          _priceField(_max, 'Max'),
                        ],
                      ),
                      const SizedBox(height: 18),
                    ],
                    _section('Rating', [
                      for (final r in <double?>[null, 3, 4, 4.5])
                        _chip(r == null ? 'Any' : '${_text(r)}+ stars',
                            _rating == r, () => _rating = r),
                    ]),
                    _section('Business category', [
                      _chip('All', _industry == null, () => _industry = null),
                      for (final c in widget.categories)
                        _chip(businessCategoryLabel(context, c), _industry == c,
                            () => _industry = c),
                    ]),
                    _toggle('Offers and discounts only', _deals,
                        (v) => _deals = v),
                    if (widget.openHours)
                      _toggle('Open now', _open, (v) => _open = v),
                    if (widget.deliverable)
                      _toggle('Delivery available', _delivery,
                          (v) => _delivery = v),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: WaUi.primaryButtonHeight,
                    child: ElevatedButton(
                      onPressed: _apply,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: const StadiumBorder(),
                      ),
                      child: const Text(
                        'Show results',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
