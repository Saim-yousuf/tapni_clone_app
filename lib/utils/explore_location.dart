import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ExploreLocation {
  final String label;
  final double latitude;
  final double longitude;
  final bool isCurrent;
  final int radiusKm;

  const ExploreLocation({
    required this.label,
    required this.latitude,
    required this.longitude,
    this.isCurrent = false,
    this.radiusKm = 25,
  });

  static const radiusOptions = [5, 10, 25, 50, 100];
  static const _key = 'explore_location';

  ExploreLocation copyWith({int? radiusKm}) => ExploreLocation(
        label: label,
        latitude: latitude,
        longitude: longitude,
        isCurrent: isCurrent,
        radiusKm: radiusKm ?? this.radiusKm,
      );

  static Future<ExploreLocation?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return ExploreLocation(
        label: json['label'] as String,
        latitude: (json['lat'] as num).toDouble(),
        longitude: (json['lng'] as num).toDouble(),
        isCurrent: json['current'] == true,
        radiusKm: (json['radius'] as num?)?.toInt() ?? 25,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({
        'label': label,
        'lat': latitude,
        'lng': longitude,
        'current': isCurrent,
        'radius': radiusKm,
      }),
    );
  }
}

String? englishPlaceName(Iterable<String?> names) {
  for (final name in names) {
    final value = (name ?? '')
        .replaceFirst(RegExp(r'\s+(District|Division|Tehsil|Taluka)$'), '')
        .trim();
    if (RegExp(r'^[\u0020-\u024F]+$').hasMatch(value)) return value;
  }
  return null;
}

String isolateText(String text) => '\u2068$text\u2069';

String formatDistanceKm(double km) =>
    km < 0.1 ? '<100 m' : '${km.toStringAsFixed(1)} km';

class ExplorePlaceHit {
  final String title;
  final String subtitle;
  final double latitude;
  final double longitude;

  const ExplorePlaceHit({
    required this.title,
    required this.subtitle,
    required this.latitude,
    required this.longitude,
  });
}

class ExploreGeocoder {
  static const _headers = {'User-Agent': 'BarqodyApp/1.0'};

  static Future<List<ExplorePlaceHit>?> search(String query) async {
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
        'format': 'jsonv2',
        'q': query,
        'limit': '6',
        'accept-language': 'en',
        'namedetails': '1',
      });
      final res = await http
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) return null;
      final list = jsonDecode(res.body) as List;
      return list.whereType<Map>().map((hit) {
        final parts = (hit['display_name']?.toString() ?? '')
            .split(',')
            .map((p) => p.trim())
            .where((p) => p.isNotEmpty)
            .toList();
        final name = hit['name']?.toString().trim() ?? '';
        final fallback = name.isNotEmpty
            ? name
            : (parts.isEmpty ? query : parts.first);
        return ExplorePlaceHit(
          title: englishPlaceName([
                (hit['namedetails'] as Map?)?['name:en']?.toString(),
                name,
                ...parts,
              ]) ??
              fallback,
          subtitle: parts.skip(1).join(', '),
          latitude: double.parse(hit['lat'].toString()),
          longitude: double.parse(hit['lon'].toString()),
        );
      }).toList();
    } catch (_) {
      return null;
    }
  }

  static Future<String?> cityAt(double lat, double lng) async {
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
        'format': 'jsonv2',
        'lat': '$lat',
        'lon': '$lng',
        'zoom': '10',
        'accept-language': 'en',
        'namedetails': '1',
      });
      final res = await http
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 6));
      if (res.statusCode != 200) return null;
      final body = jsonDecode(res.body) as Map;
      final address = body['address'] as Map?;
      final city = (address?['city'] ??
              address?['town'] ??
              address?['village'] ??
              address?['state_district'])
          ?.toString();
      return englishPlaceName([
        (body['namedetails'] as Map?)?['name:en']?.toString(),
        city,
        address?['county']?.toString(),
        address?['state_district']?.toString(),
      ]) ??
          city;
    } catch (_) {
      return null;
    }
  }
}
