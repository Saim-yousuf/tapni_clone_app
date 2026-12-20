import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:tapni_app/screens/draws/user_draw_detail_screen.dart';
import 'package:tapni_app/services/push_notification_service.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/draw_deep_link.dart';

/// Handles `barqody://draw/{id}` and `https://barqody.com/draw/{id}` (cold + warm).
class DrawLinkService {
  DrawLinkService._();

  static final AppLinks _appLinks = AppLinks();
  static StreamSubscription<Uri>? _sub;
  static String? _pendingDrawId;

  static String? get pendingDrawId => _pendingDrawId;

  static Future<void> initialize() async {
    if (kIsWeb) return;
    try {
      final initial = await _appLinks.getInitialLink();
      _captureUri(initial);
      _sub ??= _appLinks.uriLinkStream.listen(_captureUri);
    } catch (e) {
      debugPrint('DrawLinkService.init: $e');
    }
  }

  static void _captureUri(Uri? uri) {
    if (uri == null) return;
    final link = DrawDeepLink.tryParse(uri.toString());
    if (link == null) return;
    _pendingDrawId = link.drawId;
    // Warm start: navigator may already be mounted.
    unawaited(openPendingDrawIfAny());
  }

  static Future<void> openPendingDrawIfAny() async {
    final id = _pendingDrawId;
    if (id == null || id.isEmpty) return;
    final nav = PushNotificationService.navigatorKey.currentState;
    if (nav == null) return;
    _pendingDrawId = null;
    await nav.push(
      AppPageRoute(builder: (_) => UserDrawDetailScreen(drawId: id)),
    );
  }

  static Future<void> dispose() async {
    await _sub?.cancel();
    _sub = null;
  }
}