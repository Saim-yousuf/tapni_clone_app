import 'package:tapni_app/utils/api_endpoint.dart';

class DrawDeepLink {
  const DrawDeepLink({required this.drawId});

  final String drawId;

  static String appUri(String drawId) => 'barqody://draw/$drawId';

  static String webUrl(String drawId) => '${Api.baseUrl}/draw/$drawId';

  static DrawDeepLink? tryParse(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return null;

    final uri = Uri.tryParse(value);
    if (uri != null) {
      if (uri.scheme == 'barqody' && uri.host == 'draw') {
        final id = uri.pathSegments.isNotEmpty
            ? uri.pathSegments.first
            : uri.queryParameters['id'];
        if (id != null && id.isNotEmpty) {
          return DrawDeepLink(drawId: id);
        }
      }
      if (uri.host.contains('barqody') && uri.pathSegments.contains('draw')) {
        final i = uri.pathSegments.indexOf('draw');
        if (i >= 0 && i + 1 < uri.pathSegments.length) {
          return DrawDeepLink(drawId: uri.pathSegments[i + 1]);
        }
      }
    }

    final barqody = RegExp(
      r'barqody://draw/([A-Za-z0-9]+)',
      caseSensitive: false,
    ).firstMatch(value);
    if (barqody != null) {
      return DrawDeepLink(drawId: barqody.group(1)!);
    }
    return null;
  }
}