import 'dart:convert';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tapni_app/screens/chat/chat_thread_screen.dart';
import 'package:tapni_app/firebase_options.dart';
import 'package:tapni_app/models/stored_account.dart';
import 'package:tapni_app/providers/invitation_provider.dart';
import 'package:tapni_app/providers/notification_provider.dart';
import 'package:tapni_app/providers/subscription_provider.dart';
import 'package:tapni_app/repository/auth_repo.dart';
import 'package:tapni_app/services/account_storage.dart';
import 'package:tapni_app/services/device_session_guard.dart';
import 'package:tapni_app/services/notification_router.dart';
import 'package:tapni_app/utils/preference_helper.dart';
import 'package:tapni_app/utils/release_features.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await SharedPrefHelper.getInstance();
  await SharedPrefHelper.reload();

  final type = message.data['type']?.toString() ?? '';
  final action = message.data['action']?.toString() ?? '';
  if (type != 'device_session' || action != 'logged_out') return;

  final sessionId = message.data['deviceSessionId']?.toString() ?? '';
  final activeSession = SharedPrefHelper.getString(
    SharedPrefHelper.utils.activeDeviceSessionId,
  );
  if (sessionId.isNotEmpty &&
      activeSession.isNotEmpty &&
      sessionId != activeSession) {
    await AccountStorage.removeBySessionId(sessionId);
    return;
  }

  await SharedPrefHelper.putBool(
    SharedPrefHelper.utils.pendingRemoteLogout,
    true,
  );
  if (sessionId.isNotEmpty) {
    await SharedPrefHelper.putString(
      SharedPrefHelper.utils.pendingRemoteLogoutSessionId,
      sessionId,
    );
  }

  // Clear local session so app cannot continue authenticated offline.
  final active = AccountStorage.getActiveAccount();
  if (active != null) {
    await AccountStorage.removeActive();
  }
}

class PushNotificationService {
  PushNotificationService._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  static final AuthRepo _authRepo = AuthRepo();

  static bool _initialized = false;
  static String? _currentToken;
  static VoidCallback? onOrderNotification;

  static const _channels = {
    'orders': (
      id: 'orders',
      name: 'Order Notifications',
      description: 'New orders and status updates',
    ),
    'leads': (
      id: 'leads',
      name: 'Leads & Scans',
      description: 'Card scans and contact exchanges',
    ),
    'loyalty': (
      id: 'loyalty',
      name: 'Loyalty Rewards',
      description: 'Stamp updates and reward completions',
    ),
    'account': (
      id: 'account',
      name: 'Account',
      description: 'Subscription updates and employee invitations',
    ),
    'invitations': (
      id: 'invitations',
      name: 'Invitations',
      description: 'Event invitations from contacts',
    ),
    'reminders': (
      id: 'reminders',
      name: 'Reminders',
      description: 'Daily tips and booking reminders',
    ),
  };

  static Future<void> initialize() async {
    if (_initialized) return;

    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } catch (e) {
      debugPrint('PushNotificationService: Firebase init failed — $e');
      return;
    }

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    await _requestPermission();
    await _setupLocalNotifications();
    await _configureForegroundPresentation();
    _listenForMessages();
    await _syncTokenWithBackend();

    _messaging.onTokenRefresh.listen((token) async {
      _currentToken = token;
      await _syncTokenWithBackend(forceToken: token);
    });

    _initialized = true;
  }

  static Future<void> _requestPermission() async {
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (Platform.isAndroid) {
      final androidPlugin =
          _localNotifications.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestNotificationsPermission();
    }
  }

  static Future<void> _setupLocalNotifications() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/launcher_icon');
    const iosSettings = DarwinInitializationSettings();
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty) {
          _handlePayload(payload);
        }
      },
    );

    if (Platform.isAndroid) {
      final androidPlugin =
          _localNotifications.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      for (final channel in _channels.values) {
        await androidPlugin?.createNotificationChannel(
          AndroidNotificationChannel(
            channel.id,
            channel.name,
            description: channel.description,
            importance: Importance.high,
          ),
        );
      }
    }
  }

  static Future<void> _configureForegroundPresentation() async {
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  static void _listenForMessages() {
    FirebaseMessaging.onMessage.listen((message) async {
      final data = message.data;
      if (data['type']?.toString() == 'device_session' &&
          data['action']?.toString() == 'logged_out') {
        await DeviceSessionGuard.instance.handlePushLogout(
          deviceSessionId: data['deviceSessionId']?.toString(),
        );
        return;
      }
      final recipient = data['recipientId']?.toString() ?? '';
      if (recipient.isNotEmpty &&
          AccountStorage.getActiveAccount()?.userId != 'legacy' &&
          AccountStorage.findAccountByEmailOrId(userId: recipient) == null) {
        return;
      }
      final active = AccountStorage.getActiveAccount()?.userId ?? '';
      final viewing =
          data['type']?.toString() == 'chat' &&
          data['threadId']?.toString() == ChatThreadScreen.openThreadId &&
          (recipient.isEmpty || recipient == active);
      if (!viewing) await _showLocalNotification(message);
      _refreshInAppState(data);
    });

    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessage);

    _messaging.getInitialMessage().then((message) async {
      if (message == null) return;
      final id = message.messageId ?? jsonEncode(message.data);
      if (await _launchAlreadyHandled('fcm:$id')) return;
      _handleMessage(message);
    });

    _localNotifications.getNotificationAppLaunchDetails().then((details) async {
      final response = details?.notificationResponse;
      final payload = response?.payload;
      if (details?.didNotificationLaunchApp == true && payload != null) {
        if (await _launchAlreadyHandled('local:${response?.id}:$payload')) {
          return;
        }
        _handlePayload(payload);
      }
    });
  }

  /// The phone keeps reporting the notification that first opened the app on
  /// every later start. Open it once only.
  static Future<bool> _launchAlreadyHandled(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getString('last_launch_notification') == key) return true;
      await prefs.setString('last_launch_notification', key);
    } catch (_) {}
    return false;
  }

  static Future<void> syncTokenWithBackend() => _syncTokenWithBackend();

  /// Stops push for the given accounts on this phone. Defaults to the active one.
  static Future<void> removeTokenFromBackend({
    List<StoredAccount>? accounts,
  }) async {
    // Never block logout if FCM/web Firebase is unavailable.
    try {
      var token = _currentToken;
      if (token == null || token.isEmpty) {
        if (kIsWeb) return;
        token = await _messaging.getToken();
      }
      if (token == null || token.isEmpty) return;

      final active = AccountStorage.getActiveAccount();
      for (final account in accounts ?? [if (active != null) active]) {
        await _authRepo.removeFcmToken(token: token, authToken: account.token);
      }
    } catch (e) {
      debugPrint('PushNotificationService: removeToken failed — $e');
    }
  }

  /// Every account on this phone stays registered, so each one keeps
  /// receiving its notifications while another is open.
  static Future<void> _syncTokenWithBackend({String? forceToken}) async {
    final accounts = AccountStorage.getAccounts();
    if (accounts.isEmpty || kIsWeb) return;

    try {
      final token = forceToken ?? await _messaging.getToken();
      if (token == null || token.isEmpty) return;

      _currentToken = token;
      final platform = Platform.isAndroid
          ? 'android'
          : Platform.isIOS
          ? 'ios'
          : 'unknown';
      for (final account in accounts) {
        await _authRepo.saveFcmToken(
          token: token,
          platform: platform,
          authToken: account.token,
        );
      }
    } catch (e) {
      debugPrint('PushNotificationService: token sync failed — $e');
    }
  }

  static String _channelIdForType(String? type) {
    switch (type) {
      case 'profile_scan':
      case 'contact_exchange':
        return 'leads';
      case 'subscription':
      case 'employee_invitation':
      case 'follow_request':
      case 'follow_accepted':
      case 'review':
      case 'security':
      case 'username_claim':
        return 'account';
      case 'reminder':
        return 'reminders';
      case 'event_invitation':
        return 'invitations';
      case 'loyalty_stamp':
        return 'loyalty';
      case 'catalog_order':
      default:
        return 'orders';
    }
  }

  static Future<void> _showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null || Platform.isIOS) return;

    final data = message.data;
    final channelId = _channelIdForType(data['type']?.toString());
    final channel = _channels[channelId] ?? _channels['orders']!;
    final payload = jsonEncode(data);

    await _localNotifications.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: notification.title,
      body: notification.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/launcher_icon',
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      payload: payload,
    );
  }

  static void _handlePayload(String payload) {
    try {
      final data = jsonDecode(payload) as Map<String, dynamic>;
      NotificationRouter.open(data);
    } catch (e) {
      debugPrint('PushNotificationService: invalid payload — $e');
    }
  }

  static void _handleMessage(RemoteMessage message) {
    final data = message.data;
    if (data['type']?.toString() == 'device_session' &&
        data['action']?.toString() == 'logged_out') {
      DeviceSessionGuard.instance.handlePushLogout(
        deviceSessionId: data['deviceSessionId']?.toString(),
      );
      return;
    }
    NotificationRouter.open(data);
  }

  static void _refreshInAppState(Map<String, dynamic> data) {
    final context = navigatorKey.currentContext;
    if (context == null) return;

    Provider.of<NotificationProvider>(context, listen: false).refresh();

    final recipient = data['recipientId']?.toString() ?? '';
    final active = AccountStorage.getActiveAccount()?.userId ?? '';
    if (recipient.isNotEmpty && active.isNotEmpty && recipient != active) return;

    final type = data['type']?.toString() ?? '';
    if (type == 'catalog_order') {
      onOrderNotification?.call();
    }
    if (type == 'event_invitation') {
      Provider.of<InvitationProvider>(context, listen: false)
          .fetchReceivedQuiet();
    }
    if (type == 'subscription' && ReleaseFeatures.canUseBusinessPro) {
      Provider.of<SubscriptionProvider>(context, listen: false)
          .checkSubscriptionStatus();
    }
  }
}
