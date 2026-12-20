import 'package:flutter/material.dart';
import 'package:tapni_app/l10n/app_localizations.dart';
import 'package:tapni_app/l10n/draw_localizations_ext.dart';

class DrawTypeInfo {
  const DrawTypeInfo(this.id, this.title, this.subtitle, this.icon);

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
}

const kDrawTypes = <DrawTypeInfo>[
  DrawTypeInfo(
    'social_giveaway',
    'Social giveaway',
    'Follow and open social links',
    Icons.campaign_outlined,
  ),
  DrawTypeInfo(
    'shop_visit',
    'Shop visit',
    'Scan a QR at your shop',
    Icons.qr_code_scanner_rounded,
  ),
  DrawTypeInfo(
    'buyer_draw',
    'Buyer draw',
    'Order, booking or bill code',
    Icons.shopping_bag_outlined,
  ),
  DrawTypeInfo(
    'match_predict',
    'Match predict',
    'Score and winner pick',
    Icons.sports_soccer_outlined,
  ),
  DrawTypeInfo(
    'quiz',
    'Quiz',
    'Correct answers enter the draw',
    Icons.quiz_outlined,
  ),
  DrawTypeInfo(
    'vote_poll',
    'Vote / Poll',
    'Live results, optional draw',
    Icons.how_to_vote_outlined,
  ),
  DrawTypeInfo(
    'photo_contest',
    'Photo contest',
    'Submissions and votes',
    Icons.photo_camera_outlined,
  ),
  DrawTypeInfo(
    'name_picker',
    'Name picker',
    'Paste comments, pick live',
    Icons.shuffle_rounded,
  ),
];

DrawTypeInfo? drawTypeInfo(String id) {
  for (final t in kDrawTypes) {
    if (t.id == id) return t;
  }
  return null;
}

String drawTypeLabel(String id, [AppLocalizations? l10n]) {
  if (l10n != null) return l10n.drawTypeTitle(id);
  return drawTypeInfo(id)?.title ?? 'Draw';
}