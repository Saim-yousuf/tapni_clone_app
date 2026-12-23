class DrawQrScanTarget {
  const DrawQrScanTarget({
    required this.drawId,
    this.qrToken,
    this.raw,
  });

  final String drawId;
  final String? qrToken;
  final String? raw;
}

class DrawQrParser {
  DrawQrParser._();

  static DrawQrScanTarget? tryParse(String value) {
    final raw = value.trim();
    if (raw.isEmpty) return null;

    final uri = Uri.tryParse(raw);
    if (uri != null && uri.scheme == 'barqody' && uri.host == 'draw') {
      final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
      final id = segments.isNotEmpty ? segments.first : '';
      if (id.isNotEmpty) {
        final qr = uri.queryParameters['qr'];
        return DrawQrScanTarget(drawId: id, qrToken: qr, raw: raw);
      }
    }

    final legacy = RegExp(
      r'barqody://draw/([a-fA-F0-9]{24})',
      caseSensitive: false,
    ).firstMatch(raw);
    if (legacy != null) {
      final id = legacy.group(1)!;
      final qrMatch = RegExp(r'[?&]qr=([^&]+)').firstMatch(raw);
      final qr = qrMatch != null ? Uri.decodeComponent(qrMatch.group(1)!) : null;
      return DrawQrScanTarget(drawId: id, qrToken: qr, raw: raw);
    }

    return null;
  }
}