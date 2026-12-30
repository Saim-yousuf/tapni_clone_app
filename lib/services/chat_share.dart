import 'package:flutter/material.dart';
import 'package:tapni_app/models/loyalty_card_design.dart';
import 'package:provider/provider.dart';
import 'package:tapni_app/models/chat_thread_summary.dart';
import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/models/business_offer.dart';
import 'package:tapni_app/models/catalog_item.dart';
import 'package:tapni_app/models/explore_business.dart';
import 'package:tapni_app/models/reward.dart';
import 'package:tapni_app/providers/chat_provider.dart';
import 'package:tapni_app/providers/profile_provider.dart';
import 'package:tapni_app/screens/find_user_screen.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/money_format.dart';
import 'package:tapni_app/widgets/chat_pick_recipient_sheet.dart';
import 'package:tapni_app/widgets/app_toast.dart';

class ChatShare {
  ChatShare._();

  static String catalogKindForType(String catalogType) {
    switch (catalogType) {
      case 'menu':
        return 'menu_item';
      case 'services':
        return 'service';
      case 'portfolio':
        return 'portfolio';
      case 'products':
      default:
        return 'product';
    }
  }

  static Map<String, dynamic> exploreItemOnlySnapshot(ExploreItem item) {
    final image = (item.image ?? '').trim();
    return {
      'title': item.name,
      'subtitle': item.price > 0
          ? '${item.businessName} · ${formatMoney(item.price, currency: item.currency)}'
          : item.businessName,
      'imageUrl': image,
      'username': item.businessUsername,
      'catalogType': item.catalogType,
      'itemName': item.name,
      'businessName': item.businessName,
    };
  }

  static dynamic _stripData(dynamic v) {
    if (v is String) return v.startsWith('data:') ? '' : v;
    if (v is List) return [for (final e in v) _stripData(e)];
    if (v is Map)
      return {for (final e in v.entries) e.key: _stripData(e.value)};
    return v;
  }

  static Map<String, dynamic>? _designSnapshot(LoyaltyCardDesign? design) {
    if (design == null || !design.hasLayers) return null;
    return Map<String, dynamic>.from(_stripData(design.toJson()) as Map);
  }

  static Map<String, dynamic> rewardOfferSnapshot(ExploreOffer offer) {
    final image = (offer.logo ?? offer.businessPhoto ?? '').trim();
    return {
      'title': offer.title.isNotEmpty ? offer.title : offer.rewardTitle,
      'subtitle': offer.businessName,
      'imageUrl': image,
      'businessUsername': offer.businessUsername,
      'businessId': offer.businessId,
      'businessName': offer.businessName,
      'design': _designSnapshot(offer.design),
    };
  }

  static Map<String, dynamic> rewardEnrollmentSnapshot(
    RewardEnrollment enrollment,
  ) {
    final program = enrollment.program;
    final title = program?.title.isNotEmpty == true
        ? program!.title
        : 'Reward card';
    final image = (program?.businessPhoto ?? program?.logo ?? '').trim();
    return {
      'title': title,
      'subtitle': program?.businessName?.isNotEmpty == true
          ? program!.businessName!
          : '${enrollment.stamps} stamps',
      'imageUrl': image,
      'programId': program?.id ?? enrollment.programId,
      'businessId': program?.businessId ?? '',
      'businessName': program?.businessName ?? '',
      'businessUsername': program?.businessUsername ?? '',
      'design': _designSnapshot(program?.design),
    };
  }

  static Map<String, dynamic> couponSnapshot(ExploreCoupon coupon) {
    final label = coupon.discountType == 'percentage'
        ? '${coupon.discountValue.toStringAsFixed(0)}% off'
        : formatMoney(coupon.discountValue, currency: coupon.currency);
    return {
      'title': coupon.title,
      'subtitle': coupon.code.isNotEmpty
          ? '${coupon.businessName} · ${coupon.code}'
          : '$label · ${coupon.businessName}',
      'imageUrl': coupon.businessPhoto ?? '',
      'code': coupon.code,
      'businessUsername': coupon.businessUsername,
    };
  }

  static Map<String, dynamic> businessOfferSnapshot(
    BusinessOffer offer, {
    String businessName = '',
  }) {
    final label = offer.discountType == 'percentage'
        ? '${offer.discountValue.toStringAsFixed(0)}% OFF'
        : '${offer.discountValue.toStringAsFixed(0)} OFF';
    return {
      'title': offer.title,
      'subtitle': businessName.isNotEmpty ? '$businessName · $label' : label,
      'code': offer.code,
    };
  }

  static Map<String, dynamic> exploreItemSnapshot({
    required ExploreItem exploreItem,
    required CatalogItem catalogItem,
    required String businessName,
    required String username,
    required String catalogType,
    required String currency,
  }) {
    final image = catalogItem.imageUrl.trim().isNotEmpty
        ? catalogItem.imageUrl.trim()
        : (exploreItem.image ?? '').trim();
    final price = catalogItem.displayPrice;
    return {
      'title': catalogItem.name,
      'subtitle': price > 0
          ? '$businessName · ${formatMoney(price, currency: currency)}'
          : businessName,
      'imageUrl': image,
      'username': username,
      'catalogType': catalogType,
      'itemName': catalogItem.name,
      'businessName': businessName,
    };
  }

  static Map<String, dynamic> drawSnapshot(BusinessDraw draw) {
    final image =
        (draw.coverImage?.trim().isNotEmpty == true
                ? draw.coverImage!
                : draw.businessCover ?? '')
            .trim();
    return {
      'title': draw.title,
      'subtitle': draw.businessName?.trim().isNotEmpty == true
          ? draw.businessName!.trim()
          : 'Draw',
      'imageUrl': image,
    };
  }

  static Map<String, dynamic> drawRowSnapshot(MyDrawRow row) {
    return {
      'title': row.title,
      'subtitle': row.businessName.isNotEmpty ? row.businessName : 'Draw',
      'imageUrl': row.coverImage ?? '',
    };
  }

  static Map<String, dynamic> profileSnapshot({
    required String userId,
    required String name,
    required String username,
    String profilePhoto = '',
  }) {
    return {
      'title': name,
      'subtitle': username.isNotEmpty ? '@$username' : 'Profile',
      'imageUrl': profilePhoto,
      'username': username,
      'userId': userId,
    };
  }

  static Future<bool> sendCard(
    BuildContext context, {
    required String kind,
    required String refId,
    required Map<String, dynamic> snapshot,
    String caption = '',
  }) async {
    final pick = await showChatPickRecipientSheet(context);
    if (pick == null || !context.mounted) return false;

    String threadId = pick.threadId;
    ChatPeerSummary peer = pick.peer;

    if (threadId.isEmpty && pick.recipientId.isNotEmpty) {
      final opened = await context.read<ChatProvider>().openThreadWithUser(
        pick.recipientId,
      );
      if (!context.mounted) return false;
      threadId = opened.threadId ?? '';
      if (threadId.isEmpty) {
        showAppToast(
          context,
          opened.error ?? 'Could not open chat',
          kind: AppToastKind.error,
        );
        return false;
      }
      for (final t in context.read<ChatProvider>().threads) {
        if (t.id == threadId) {
          peer = t.peer;
          break;
        }
      }
    }

    if (threadId.isEmpty) return false;

    final senderId = context.read<ProfileProvider>().profile.id ?? '';
    await context.read<ChatProvider>().sendCard(
      threadId: threadId,
      kind: kind,
      refId: refId,
      snapshot: snapshot,
      caption: caption,
      senderId: senderId,
    );
    if (!context.mounted) return false;
    showAppToast(
      context,
      'Sent to ${peer.displayName}',
      kind: AppToastKind.success,
    );
    return true;
  }

  static Future<void> pickProfileAndSend(BuildContext context) async {
    PublicUserResult? user;
    await Navigator.of(context).push(
      AppPageRoute(
        builder: (ctx) => FindUserScreen(
          title: 'Share profile',
          onUserSelected: (u) async {
            user = u;
            Navigator.of(ctx).pop();
          },
        ),
      ),
    );
    if (user == null || !context.mounted) return;
    final u = user!;
    await sendCard(
      context,
      kind: 'profile',
      refId: u.id,
      snapshot: profileSnapshot(
        userId: u.id,
        name: u.businessName.isNotEmpty ? u.businessName : u.name,
        username: u.username,
        profilePhoto: u.profilePhoto ?? '',
      ),
    );
  }
}
