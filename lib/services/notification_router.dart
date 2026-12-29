import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tapni_app/providers/chat_provider.dart';
import 'package:tapni_app/providers/auth_provider.dart';
import 'package:tapni_app/providers/notification_provider.dart';
import 'package:tapni_app/providers/profile_provider.dart';
import 'package:tapni_app/screens/analytics_screen.dart';
import 'package:tapni_app/screens/draws/my_draws_screen.dart';
import 'package:tapni_app/screens/draws/user_draw_detail_screen.dart';
import 'package:tapni_app/screens/attendance/employee/employee_invitations_screen.dart';
import 'package:tapni_app/screens/draws/business_draw_detail_screen.dart';
import 'package:tapni_app/screens/draws/business_draw_winners_screen.dart';
import 'package:tapni_app/screens/draws/user_draw_detail_screen.dart';
import 'package:tapni_app/screens/draws/user_draw_joined_screen.dart';
import 'package:tapni_app/screens/draws/user_draw_result_screen.dart';
import 'package:tapni_app/screens/draws/user_draw_winner_screen.dart';
import 'package:tapni_app/screens/business/business_suite_shell_screen.dart';
import 'package:tapni_app/screens/business/open_business_website.dart';
import 'package:tapni_app/screens/business/staff_management_hub_screen.dart';
import 'package:tapni_app/screens/explore_screen.dart';
import 'package:tapni_app/screens/invitations/invitation_detail_screen.dart';
import 'package:tapni_app/screens/invitations/invitations_home_screen.dart';
import 'package:tapni_app/screens/leads_screen.dart';
import 'package:tapni_app/screens/chat/chat_thread_screen.dart';
import 'package:tapni_app/models/chat_thread_summary.dart';
import 'package:tapni_app/screens/linked_devices/linked_devices_screen.dart';
import 'package:tapni_app/screens/loyalty_program/business/loyalty_hub_screen.dart';
import 'package:tapni_app/screens/loyalty_program/customer/customer_loyalty_home_screen.dart';
import 'package:tapni_app/screens/main_shell.dart';
import 'package:tapni_app/screens/my_username_claims_screen.dart';
import 'package:tapni_app/screens/notifications_screen.dart';
import 'package:tapni_app/screens/offers/business_offers_screen.dart';
import 'package:tapni_app/screens/orders/order_detail_screen.dart';
import 'package:tapni_app/screens/qr_code_screen.dart';
import 'package:tapni_app/screens/reviews_list_screen.dart';
import 'package:tapni_app/screens/scan_screen.dart';
import 'package:tapni_app/screens/scanned_profile_screen.dart';
import 'package:tapni_app/screens/social_links_screen.dart';
import 'package:tapni_app/screens/splash_screen.dart';
import 'package:tapni_app/screens/subscription_screen.dart';
import 'package:tapni_app/services/account_storage.dart';
import 'package:tapni_app/services/push_notification_service.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/preference_helper.dart';
import 'package:tapni_app/utils/release_features.dart';
import 'package:tapni_app/widgets/app_toast.dart';

/// Opens the screen a notification is about, on top of the current one so
/// that back returns to where the person was.
class NotificationRouter {
  NotificationRouter._();

  static Map<String, dynamic>? _pending;
  static int _homeCount = 0;

  static bool get hasPending => _pending != null;

  static void homeMounted() {
    _homeCount++;
    WidgetsBinding.instance.addPostFrameCallback((_) => _openPending());
  }

  static void homeDisposed() {
    if (_homeCount > 0) _homeCount--;
  }

  static Future<void> open(Map<String, dynamic> data) async {
    _pending = Map<String, dynamic>.from(data);
    if (_homeCount > 0) await _openPending();
  }

  static Future<void> _openPending() async {
    final data = _pending;
    final navigator = PushNotificationService.navigatorKey.currentState;
    final context = PushNotificationService.navigatorKey.currentContext;
    if (data == null || navigator == null || context == null) return;

    final recipient = data['recipientId']?.toString() ?? '';
    final signedIn = SharedPrefHelper.getString(
      SharedPrefHelper.utils.authorizedToken,
    ).isNotEmpty;
    if (!signedIn) {
      _pending = null;
      return;
    }
    final active = AccountStorage.getActiveAccount();
    if (recipient.isNotEmpty &&
        active != null &&
        active.userId != recipient &&
        active.userId != 'legacy') {
      await _switchAccount(context, navigator, recipient);
      return;
    }

    _pending = null;
    final id = data['notificationId']?.toString() ?? '';
    if (id.isNotEmpty) {
      unawaited(context.read<NotificationProvider>().markRead(id));
    }
    await _show(context, navigator, data);
  }

  static Future<void> _switchAccount(
    BuildContext context,
    NavigatorState navigator,
    String userId,
  ) async {
    final account = AccountStorage.findAccountByEmailOrId(userId: userId);
    if (account == null) {
      _pending = null;
      return;
    }
    final ok = await context.read<AuthProvider>().switchAccount(
      userId,
      context,
    );
    if (!ok) {
      _pending = null;
      return;
    }
    unawaited(
      navigator.pushAndRemoveUntil(
        AppPageRoute(builder: (_) => const SplashScreen()),
        (_) => false,
      ),
    );
    if (context.mounted) {
      showAppToast(
        context,
        'Switched to ${account.name}',
        kind: AppToastKind.info,
      );
    }
  }

  static Future<void> _show(
    BuildContext context,
    NavigatorState navigator,
    Map<String, dynamic> data,
  ) async {
    String value(String key) => data[key]?.toString() ?? '';
    final type = value('type');
    final action = value('action');
    final orderId = value('orderId');

    void push(Widget screen) {
      unawaited(navigator.push(AppPageRoute(builder: (_) => screen)));
    }

    final drawId = value('drawId');
    final dataRoute = value('route');

    switch (type) {
      case 'draw':
      case 'draw_result':
        if (drawId.isEmpty) return;
        push(UserDrawDetailScreen(drawId: drawId));
      case 'draw_win':
        if (drawId.isEmpty) return;
        push(UserDrawDetailScreen(drawId: drawId));
      case 'draw_business':
        if (drawId.isEmpty) return;
        if (dataRoute.contains('my_draws')) {
          push(const MyDrawsScreen());
        } else {
          push(BusinessDrawDetailScreen(drawId: drawId));
        }
      case 'catalog_order':
        if (orderId.isEmpty) return;
        push(
          OrderDetailScreen(
            orderId: orderId,
            isBusinessView: value('isBusinessView') == 'true',
          ),
        );
      case 'profile_scan':
        push(const AnalyticsScreen(showBackButton: true));
      case 'contact_exchange':
        push(const LeadsScreen(showBackButton: true));
      case 'chat':
        final threadId = value('threadId');
        if (threadId.isEmpty) return;
        final chat = context.read<ChatProvider>();
        await chat.fetchThreads(silent: true);
        ChatPeerSummary? peer;
        for (final thread in chat.threads) {
          if (thread.id == threadId) peer = thread.peer;
        }
        push(
          ChatThreadScreen(
            threadId: threadId,
            peer:
                peer ??
                ChatPeerSummary(id: value('peerId'), name: value('title')),
          ),
        );
      case 'subscription':
        if (ReleaseFeatures.canUseBusinessPro) push(SubscriptionScreen());
      case 'loyalty_stamp':
        if (action == 'reward_claim_requested' && orderId.isNotEmpty) {
          push(OrderDetailScreen(orderId: orderId, isBusinessView: true));
        } else if (action == 'reward_claim_requested' ||
            action == 'stamp_completed_business') {
          push(const LoyaltyHubScreen());
        } else if (ReleaseFeatures.canUseShopping) {
          push(const CustomerLoyaltyHomeScreen());
        }
      case 'employee_invitation':
        if (!ReleaseFeatures.canUseWorkplace) return;
        push(
          action == 'invited'
              ? const EmployeeInvitationsScreen()
              : const StaffManagementHubScreen(),
        );
      case 'event_invitation':
        final invitationId = value('invitationId');
        push(
          invitationId.isEmpty
              ? const InvitationsHomeScreen()
              : InvitationDetailScreen(invitationId: invitationId),
        );
      case 'draw_business':
        final bizDrawId = value('drawId');
        if (bizDrawId.isEmpty) return;
        final bizAction = value('action');
        if (bizAction == 'prize_claimed') {
          push(BusinessDrawWinnersScreen(drawId: bizDrawId));
        } else {
          push(BusinessDrawDetailScreen(drawId: bizDrawId));
        }
      case 'draw_win':
      case 'draw_result':
      case 'draw':
        final drawId = value('drawId');
        if (drawId.isEmpty) return;
        final drawAction = value('action');
        switch (drawAction) {
          case 'joined':
            push(
              UserDrawJoinedScreen(
                drawId: drawId,
                title: value('title'),
                initialEntryNumber:
                    int.tryParse(value('entryNumber')),
                initialTicketCount: 1,
              ),
            );
          case 'won':
          case 'backup_promoted':
          case 'claim_reminder':
            push(UserDrawWinnerScreen(drawId: drawId));
          case 'lost':
            push(UserDrawResultScreen(drawId: drawId));
          case 'new_draw':
          case 'ending_soon_join':
          case 'ending_soon_joined':
          case 'admin_stopped':
            push(UserDrawDetailScreen(drawId: drawId));
          default:
            push(UserDrawDetailScreen(drawId: drawId));
        }
      case 'follow_request':
        push(const NotificationsScreen());
      case 'follow_accepted':
        final username = value('username');
        final userId = value('userId');
        if (username.isNotEmpty) {
          push(ScannedProfileScreen(username: username));
        } else if (userId.isNotEmpty) {
          push(ScannedProfileScreen(user: userId));
        }
      case 'review':
        final profile = await _loadedProfile(context);
        if (profile == null) return;
        push(
          ReviewsListScreen(profile: profile.profile, isOwnProfile: true),
        );
      case 'security':
        push(const LinkedDevicesScreen());
      case 'username_claim':
        push(const MyUsernameClaimsScreen());
      case 'reminder':
        await _showReminder(context, navigator, action, data);
    }
  }

  static Future<ProfileProvider?> _loadedProfile(BuildContext context) async {
    final profile = context.read<ProfileProvider>();
    if (!profile.hasLoadedProfile) await profile.fetchProfile();
    return context.mounted ? profile : null;
  }

  static Future<void> _showReminder(
    BuildContext context,
    NavigatorState navigator,
    String action,
    Map<String, dynamic> data,
  ) async {
    void push(Widget screen) {
      unawaited(navigator.push(AppPageRoute(builder: (_) => screen)));
    }

    switch (action) {
      case 'booking_today':
        final orderId = data['orderId']?.toString() ?? '';
        if (orderId.isEmpty) return;
        push(
          OrderDetailScreen(
            orderId: orderId,
            isBusinessView: data['isBusinessView']?.toString() == 'true',
          ),
        );
      case 'pending_orders':
      case 'today_bookings':
        push(const BusinessSuiteShellScreen(initialTab: 1));
      case 'business_home':
        push(const BusinessSuiteShellScreen());
      case 'add_items':
      case 'publish_website':
        final profile = await _loadedProfile(context);
        if (profile == null || !context.mounted) return;
        await openBusinessWebsite(
          context,
          page: action == 'publish_website'
              ? BusinessSitePage.settings
              : BusinessSitePage.catalog,
        );
      case 'add_offer':
        push(const BusinessOffersScreen());
      case 'analytics':
        push(const AnalyticsScreen(showBackButton: true));
      case 'share_card':
        push(const QrCodeScreen());
      case 'scan_card':
        push(const ScanScreen());
      case 'explore':
        if (ReleaseFeatures.canOpenExplore) push(const ExploreScreen());
      case 'add_links':
        push(const SocialLinksScreen());
      case 'follow_requests':
        push(const NotificationsScreen());
      case 'edit_profile':
        context.read<ProfileProvider>().setEditingProfile(true);
        unawaited(
          navigator.pushAndRemoveUntil(
            AppPageRoute(
              builder: (_) => const MainShell(currentPage: 'My Card'),
            ),
            (_) => false,
          ),
        );
    }
  }
}
