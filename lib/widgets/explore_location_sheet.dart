import 'package:flutter/material.dart';
import 'package:tapni_app/models/explore_business.dart';
import 'package:tapni_app/repository/explore_repo.dart';
import 'package:tapni_app/utils/explore_location.dart';
import 'package:tapni_app/utils/location_helper.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';

Future<ExploreLocation?> showExploreLocationSheet(
  BuildContext context, {
  ExploreLocation? current,
}) {
  return showModalBottomSheet<ExploreLocation>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _LocationSheet(current: current),
  );
}

class _LocationSheet extends StatefulWidget {
  final ExploreLocation? current;

  const _LocationSheet({this.current});

  @override
  State<_LocationSheet> createState() => _LocationSheetState();
}

class _LocationSheetState extends State<_LocationSheet> {
  final _repo = ExploreRepo();
  final _controller = TextEditingController();

  late int _radius = widget.current?.radiusKm ?? 25;
  List<ExplorePlace> _places = const [];
  List<ExplorePlaceHit> _hits = const [];
  bool _searching = false;
  bool _locating = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _loadPlaces();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadPlaces() async {
    final res = await _repo.getPlaces();
    if (!mounted || !res.success) return;
    setState(() => _places = _repo.parsePlaces(res.data));
  }

  Future<void> _search() async {
    final query = _controller.text.trim();
    if (query.length < 2 || _searching) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _searching = true;
      _message = null;
      _hits = const [];
    });
    final hits = await ExploreGeocoder.search(query);
    if (!mounted) return;
    setState(() {
      _searching = false;
      _hits = hits ?? const [];
      if (hits == null) {
        _message = 'Could not search places. Check your internet.';
      } else if (hits.isEmpty) {
        _message = 'No place found for "$query".';
      }
    });
  }

  Future<void> _useCurrent() async {
    setState(() {
      _locating = true;
      _message = null;
    });
    final allowed = await LocationHelper.ensurePermission(openSettings: true);
    final loc = allowed
        ? await LocationHelper.getCurrentLocation(openSettings: false)
        : null;
    if (!mounted) return;
    if (loc == null) {
      setState(() {
        _locating = false;
        _message = allowed
            ? 'Could not get GPS. Search your city above.'
            : 'Location allow karein, ya upar se city search karein.';
      });
      return;
    }
    final city = await ExploreGeocoder.cityAt(loc.latitude, loc.longitude);
    if (!mounted) return;
    Navigator.pop(
      context,
      ExploreLocation(
        label: city ?? 'Near you',
        latitude: loc.latitude,
        longitude: loc.longitude,
        isCurrent: true,
        radiusKm: _radius,
      ),
    );
  }

  void _pick(String label, double lat, double lng) {
    Navigator.pop(
      context,
      ExploreLocation(
        label: label,
        latitude: lat,
        longitude: lng,
        radiusKm: _radius,
      ),
    );
  }

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      );

  Widget _row({
    required Widget leading,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: leading,
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: subtitle == null || subtitle.isEmpty
          ? null
          : Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: WaUi.caption,
            ),
      trailing: trailing,
      onTap: onTap,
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
        child: SizedBox(
          height: media.size.height * 0.78,
          child: Column(
            children: [
              SheetHeader(
                title: 'Choose location',
                onBack: () => Navigator.pop(context),
                trailing: widget.current == null
                    ? null
                    : TextButton(
                        onPressed: () => Navigator.pop(
                          context,
                          widget.current!.copyWith(radiusKm: _radius),
                        ),
                        child: const Text(
                          'Done',
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  children: [
                    TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _search(),
                      style: const TextStyle(color: Colors.black, fontSize: 15),
                      decoration: InputDecoration(
                        hintText: 'Search a city or area, anywhere',
                        filled: true,
                        fillColor: const Color(0xFFF2F2F7),
                        prefixIcon: const Icon(Icons.search, size: 20),
                        suffixIcon: IconButton(
                          icon:
                              const Icon(Icons.arrow_forward_rounded, size: 20),
                          onPressed: _search,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    _row(
                      leading: const CircleAvatar(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        child: Icon(Icons.my_location_rounded, size: 18),
                      ),
                      title: 'Use my current location',
                      trailing: _locating
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : null,
                      onTap: _locating ? null : _useCurrent,
                    ),
                    if (_searching)
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(
                          child: CircularProgressIndicator(strokeWidth: 2.4),
                        ),
                      ),
                    if (_message != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(_message!, style: WaUi.caption),
                      ),
                    for (final hit in _hits)
                      _row(
                        leading: const Icon(Icons.location_on_outlined),
                        title: hit.title,
                        subtitle: hit.subtitle,
                        onTap: () =>
                            _pick(hit.title, hit.latitude, hit.longitude),
                      ),
                    const SizedBox(height: 12),
                    _title('Distance'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final km in ExploreLocation.radiusOptions)
                          ChoiceChip(
                            label: Text('$km km'),
                            selected: _radius == km,
                            showCheckmark: false,
                            selectedColor: Colors.black,
                            backgroundColor: const Color(0xFFF0F2F5),
                            side: BorderSide.none,
                            shape: const StadiumBorder(),
                            labelStyle: TextStyle(
                              color:
                                  _radius == km ? Colors.white : Colors.black,
                              fontWeight: FontWeight.w700,
                            ),
                            onSelected: (_) => setState(() => _radius = km),
                          ),
                      ],
                    ),
                    if (_places.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      _title('Cities on BarQody'),
                      for (final place in _places)
                        _row(
                          leading: const Icon(Icons.location_city_rounded),
                          title: place.city,
                          trailing:
                              Text('${place.count}', style: WaUi.caption),
                          onTap: () => _pick(
                            place.city,
                            place.latitude,
                            place.longitude,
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
  }
}
