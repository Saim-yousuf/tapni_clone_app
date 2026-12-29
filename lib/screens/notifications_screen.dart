import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/l10n/draw_localizations_ext.dart';
import 'package:tapni_app/models/app_notification.dart';
import 'package:tapni_app/providers/notification_provider.dart';
import 'package:tapni_app/screens/scanned_profile_screen.dart';
import 'package:tapni_app/services/notification_router.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _scroll = ScrollController();
  String? _busyId;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(context.read<NotificationProvider>().refresh());
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.position.extentAfter < 300) {
      unawaited(context.read<NotificationProvider>().loadMore());
    }
  }

  void _openProfile(AppNotification item) {
    final username = item.value('username');
    final userId = item.value('userId');
    if (username.isEmpty && userId.isEmpty) return;
    Navigator.of(context).push(
      AppPageRoute(
        builder: (_) => username.isNotEmpty
            ? ScannedProfileScreen(username: username)
            : ScannedProfileScreen(user: userId),
      ),
    );
  }

  void _onTap(AppNotification item) {
    final provider = context.read<NotificationProvider>();
    if (item.type == 'follow_request') {
      unawaited(provider.markRead(item.id));
      _openProfile(item);
      return;
    }
    if (item.type == 'reminder' && item.action == 'follow_requests') {
      unawaited(provider.markRead(item.id));
      return;
    }
    unawaited(
      NotificationRouter.open(
        {...item.routeData, 'notificationId': item.id}..remove('recipientId'),
      ),
    );
  }

  Future<void> _answerFollow(AppNotification item, bool accept) async {
    final provider = context.read<NotificationProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    setState(() => _busyId = item.id);
    final ok = await provider.answerFollowRequest(
      item.value('followId'),
      accept: accept,
    );
    if (!mounted) return;
    setState(() => _busyId = null);
    if (!ok) {
      showAppToastMessenger(
        messenger,
        l10n.somethingWentWrong,
        kind: AppToastKind.error,
      );
    } else if (accept) {
      showAppToastMessenger(
        messenger,
        l10n.requestAccepted,
        kind: AppToastKind.success,
      );
    }
  }

  void _openSettings() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Consumer<NotificationProvider>(
            builder: (context, provider, _) => SwitchListTile.adaptive(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: const Text(
                'Daily reminders',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'One helpful tip or to-do a day. Orders and bookings still reach you.',
              ),
              value: provider.dailyReminders,
              onChanged: (value) async {
                final ok = await provider.setDailyReminders(value);
                if (!ok && context.mounted) {
                  showAppToast(
                    context,
                    context.l10n.somethingWentWrong,
                    kind: AppToastKind.error,
                  );
                }
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationProvider>();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.notifications),
        leading: Center(
          child: CircleBackButton(onTap: () => Navigator.of(context).pop()),
        ),
        actions: [
          if (provider.unreadCount > 0)
            TextButton(
              onPressed: () {
                unawaited(provider.markAllRead());
                showAppToast(
                  context,
                  context.l10n.allNotificationsMarkedAsRead,
                  kind: AppToastKind.success,
                );
              },
              child: Text(
                context.l10n.readAll,
                style: TextStyle(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          IconButton(
            tooltip: 'Notification settings',
            icon: const Icon(Icons.tune_rounded),
            onPressed: _openSettings,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: scheme.onSurface,
          onRefresh: provider.refresh,
          child: _body(provider),
        ),
      ),
    );
  }

  Widget _body(NotificationProvider provider) {
    final items = provider.items;
    if (items.isEmpty) {
      if (provider.isLoading) return const _Skeleton();
      return _EmptyState(
        failed: provider.failed,
        onRetry: () => unawaited(provider.refresh()),
      );
    }

    final today = DateUtils.dateOnly(DateTime.now());
    String section(AppNotification item) {
      final day = DateUtils.dateOnly(item.createdAt);
      final age = today.difference(day).inDays;
      if (age <= 0) return 'Today';
      if (age == 1) return 'Yesterday';
      return 'Earlier';
    }

    return ListView.builder(
      controller: _scroll,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: items.length + (provider.isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= items.length) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        }
        final item = items[index];
        final label = section(item);
        final showHeader = index == 0 || section(items[index - 1]) != label;
        return Column(
          key: ValueKey(item.id),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showHeader)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            _NotificationTile(
              item: item,
              busy: _busyId == item.id,
              onTap: () => _onTap(item),
              onAnswer: (accept) => _answerFollow(item, accept),
              onProfile: () => _openProfile(item),
              onDismissed: () {
                unawaited(provider.remove(item.id));
                showAppToast(
                  this.context,
                  this.context.l10n.notificationCleared,
                  kind: AppToastKind.info,
                );
              },
            ),
          ],
        );
      },
    );
  }
}

IconData _iconFor(AppNotification item) {
  switch (item.type) {
    case 'catalog_order':
      switch (item.action) {
        case 'order_paid':
          return Icons.payments_outlined;
        case 'order_cancelled':
          return Icons.cancel_outlined;
        case 'order_refunded':
          return Icons.currency_exchange_rounded;
        default:
          return Icons.receipt_long_outlined;
      }
    case 'profile_scan':
      return Icons.qr_code_scanner_rounded;
    case 'contact_exchange':
      return Icons.person_add_alt_outlined;
    case 'follow_request':
    case 'follow_accepted':
      return Icons.how_to_reg_outlined;
    case 'loyalty_stamp':
      return Icons.card_giftcard_rounded;
    case 'draw':
    case 'draw_win':
    case 'draw_result':
    case 'draw_business':
      return Icons.celebration_outlined;
    case 'employee_invitation':
      return Icons.badge_outlined;
    case 'event_invitation':
      return Icons.mail_outline_rounded;
    case 'subscription':
      return Icons.workspace_premium_outlined;
    case 'review':
      return Icons.star_outline_rounded;
    case 'security':
      return Icons.shield_outlined;
    case 'username_claim':
      return Icons.alternate_email_rounded;
    case 'reminder':
      return item.action == 'booking_today' || item.action == 'today_bookings'
          ? Icons.event_outlined
          : Icons.lightbulb_outline_rounded;
    default:
      return Icons.notifications_outlined;
  }
}

String _timeLabel(BuildContext context, DateTime time) {
  final now = DateTime.now();
  final diff = now.difference(time);
  if (diff.inMinutes < 1) return 'Now';
  if (diff.inHours < 1) return '${diff.inMinutes}m';
  if (DateUtils.isSameDay(now, time)) return '${diff.inHours}h';
  final material = MaterialLocalizations.of(context);
  if (DateUtils.dateOnly(now).difference(DateUtils.dateOnly(time)).inDays == 1) {
    return material.formatTimeOfDay(TimeOfDay.fromDateTime(time));
  }
  return material.formatShortMonthDay(time);
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.item,
    required this.busy,
    required this.onTap,
    required this.onAnswer,
    required this.onProfile,
    required this.onDismissed,
  });

  final AppNotification item;
  final bool busy;
  final VoidCallback onTap;
  final ValueChanged<bool> onAnswer;
  final VoidCallback onProfile;
  final VoidCallback onDismissed;

  bool get _isDrawWinHighlight =>
      item.type == 'draw_win' && item.action == 'won';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final unread = !item.isRead;
    final muted = scheme.onSurface.withValues(alpha: 0.6);
    final radius = BorderRadius.circular(18);

    if (_isDrawWinHighlight) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: DrawWinNotificationCard(
          title: context.l10n.drawsWinNotificationTitle,
          body: item.body,
          timeLabel: _timeLabel(context, item.createdAt),
          onTap: onTap,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Dismissible(
        key: ValueKey('dismiss_${item.id}'),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsetsDirectional.only(end: 20),
          decoration: BoxDecoration(
            color: Colors.redAccent,
            borderRadius: radius,
          ),
          child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
        ),
        onDismissed: (_) => onDismissed(),
        child: Material(
          color: unread
              ? scheme.onSurface.withValues(alpha: 0.05)
              : Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: unread
                          ? scheme.onSurface
                          : scheme.onSurface.withValues(alpha: 0.07),
                    ),
                    child: Icon(
                      _iconFor(item),
                      size: 21,
                      color: unread ? scheme.surface : scheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                item.title,
                                style: TextStyle(
                                  fontSize: 14,
                                  height: 1.3,
                                  fontWeight: unread
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _timeLabel(context, item.createdAt),
                              style: TextStyle(fontSize: 11, color: muted),
                            ),
                          ],
                        ),
                        if (item.body.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            item.body,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.35,
                              color: unread
                                  ? scheme.onSurface.withValues(alpha: 0.85)
                                  : muted,
                            ),
                          ),
                        ],
                        if (item.type == 'follow_request') ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              FilledButton(
                                onPressed: busy ? null : () => onAnswer(true),
                                style: FilledButton.styleFrom(
                                  backgroundColor: scheme.onSurface,
                                  foregroundColor: scheme.surface,
                                  fixedSize: const Size(92, 34),
                                  minimumSize: const Size(92, 34),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  textStyle: const TextStyle(fontSize: 13),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.standard,
                                ),
                                child: Text(context.l10n.accept),
                              ),
                              OutlinedButton(
                                onPressed: busy ? null : () => onAnswer(false),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: scheme.onSurface,
                                  fixedSize: const Size(92, 34),
                                  minimumSize: const Size(92, 34),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  textStyle: const TextStyle(fontSize: 13),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.standard,
                                ),
                                child: Text(context.l10n.decline),
                              ),
                              TextButton(
                                onPressed: onProfile,
                                style: TextButton.styleFrom(
                                  foregroundColor: scheme.onSurface,
                                  visualDensity: VisualDensity.compact,
                                ),
                                child: Text(context.l10n.profile),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.failed, required this.onRetry});

  final bool failed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: constraints.maxHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.onSurface.withValues(alpha: 0.06),
                  ),
                  child: Icon(
                    failed
                        ? Icons.wifi_off_rounded
                        : Icons.notifications_none_rounded,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  failed
                      ? context.l10n.somethingWentWrong
                      : context.l10n.allCaughtUp,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                if (failed)
                  TextButton(
                    onPressed: onRetry,
                    style: TextButton.styleFrom(
                      foregroundColor: scheme.onSurface,
                    ),
                    child: const Text('Try again'),
                  )
                else
                  Text(
                    context.l10n.noNewNotificationsAtThisTime,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: scheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    final tone = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.07);
    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: tone,
        borderRadius: BorderRadius.circular(6),
      ),
    );

    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(28, 20, 28, 0),
      itemCount: 7,
      itemBuilder: (_, _) => Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [bar(140, 13), const SizedBox(height: 10), bar(220, 11)],
            ),
          ],
        ),
      ),
    );
  }
}
