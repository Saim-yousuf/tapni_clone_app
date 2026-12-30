import 'package:flutter/material.dart';
import 'package:tapni_app/models/chat_message.dart';
import 'package:tapni_app/screens/draws/user_draw_detail_screen.dart';
import 'package:tapni_app/screens/loyalty_program/customer/business_rewards_screen.dart';
import 'package:tapni_app/screens/scanned_profile_screen.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';

void openChatCard(BuildContext context, ChatCardPayload card) {
  final snap = card.snapshot ?? {};
  var username = snap['username']?.toString() ?? '';
  if (username.isEmpty) username = snap['businessUsername']?.toString() ?? '';
  switch (card.kind) {
    case 'draw':
      if (card.refId.isNotEmpty) {
        Navigator.of(context).push(
          AppPageRoute(
            builder: (_) => UserDrawDetailScreen(drawId: card.refId),
          ),
        );
      }
    case 'profile':
      if (username.isNotEmpty) {
        Navigator.of(context).push(
          AppPageRoute(
            builder: (_) => ScannedProfileScreen(username: username),
          ),
        );
      }
    case 'menu_item':
    case 'product':
    case 'service':
    case 'portfolio':
    case 'reward':
      final businessId = snap['businessId']?.toString() ?? '';
      if (businessId.isNotEmpty) {
        Navigator.of(context).push(
          AppPageRoute(
            builder: (_) => BusinessRewardsScreen(
              businessId: businessId,
              businessName: snap['businessName']?.toString() ?? '',
            ),
          ),
        );
      } else if (username.isNotEmpty) {
        Navigator.of(context).push(
          AppPageRoute(
            builder: (_) => ScannedProfileScreen(username: username),
          ),
        );
      }
    case 'coupon':
      if (username.isNotEmpty) {
        Navigator.of(context).push(
          AppPageRoute(
            builder: (_) => ScannedProfileScreen(username: username),
          ),
        );
      }
    default:
      if (username.isNotEmpty) {
        Navigator.of(context).push(
          AppPageRoute(
            builder: (_) => ScannedProfileScreen(username: username),
          ),
        );
      }
  }
}
