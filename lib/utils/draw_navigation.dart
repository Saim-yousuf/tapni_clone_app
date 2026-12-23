import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tapni_app/screens/draws/user_draw_detail_screen.dart';
import 'package:tapni_app/utils/api_endpoint.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';

class DrawNavigation {
  DrawNavigation._();

  static String publicDrawUrl(String drawId) {
    return '${Api.baseUrl}/api/draws/public/$drawId';
  }

  static Future<void> openDraw(
    BuildContext context,
    String drawId, {
    String? pendingQrRaw,
  }) {
    return Navigator.of(context).push(
      AppPageRoute(
        builder: (_) => UserDrawDetailScreen(
          drawId: drawId,
          pendingQrRaw: pendingQrRaw,
        ),
      ),
    );
  }

  static Future<void> shareDraw(String drawId, {String? title}) {
    final url = publicDrawUrl(drawId);
    return Share.share(
      title != null && title.isNotEmpty
          ? '$title — Join on BarQody\n$url'
          : 'Join this draw on BarQody\n$url',
    );
  }
}