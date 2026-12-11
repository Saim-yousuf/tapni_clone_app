import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tapni_app/providers/notification_provider.dart';
import 'package:tapni_app/screens/notifications_screen.dart';

import 'package:tapni_app/l10n/app_localizations_fallback.dart';
class NotificationIconButton extends StatelessWidget {
  NotificationIconButton({super.key, this.iconSize = 26});

  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final unreadCount =
        context.watch<NotificationProvider>().unreadCount;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          icon: Icon(Icons.notifications_outlined, size: iconSize),
          tooltip: context.l10n.notifications,
          onPressed: () {
            Navigator.of(context).push(
              AppPageRoute(builder: (_) => const NotificationsScreen()),
            );
          },
        ),
        if (unreadCount > 0)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.black,
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              child: Text(
                unreadCount > 9 ? '9+' : '$unreadCount',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }
}
