import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

Future<bool> openLinkAndWaitForReturn(String link) async {
  final url = link.startsWith('http') ? link : 'https://$link';
  final returned = Completer<void>();
  var left = false;
  final listener = AppLifecycleListener(
    onStateChange: (state) {
      if (state != AppLifecycleState.resumed) {
        left = true;
      } else if (left && !returned.isCompleted) {
        returned.complete();
      }
    },
  );
  try {
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!opened) return false;
    await returned.future;
    return true;
  } catch (_) {
    return false;
  } finally {
    listener.dispose();
  }
}
